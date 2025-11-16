import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.38.4"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // Create Supabase client with auth context
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    // Get authenticated user
    const { data: { user }, error: authError } = await supabaseClient.auth.getUser()
    if (authError || !user) {
      throw new Error('Unauthorized')
    }

    // Parse request body
    const { conversation_id, message, model = 'gpt-3.5-turbo' } = await req.json()

    if (!conversation_id || !message) {
      throw new Error('Missing required fields: conversation_id, message')
    }

    // Verify conversation ownership
    const { data: conversation, error: convError } = await supabaseClient
      .from('conversations')
      .select('id')
      .eq('id', conversation_id)
      .eq('user_id', user.id)
      .single()

    if (convError || !conversation) {
      throw new Error('Conversation not found or access denied')
    }

    // Check rate limits
    const rateLimitCheck = await checkRateLimits(supabaseClient, user.id)
    if (!rateLimitCheck.allowed) {
      throw new Error(`Rate limit exceeded. Try again in ${rateLimitCheck.retryAfter} minutes.`)
    }

    // Save user message
    const { data: userMessage, error: msgError } = await supabaseClient
      .from('messages')
      .insert({
        conversation_id,
        role: 'user',
        content: message
      })
      .select()
      .single()

    if (msgError || !userMessage) {
      throw new Error('Failed to save user message')
    }

    // Get conversation history for context
    const { data: messages, error: historyError } = await supabaseClient
      .from('messages')
      .select('role, content')
      .eq('conversation_id', conversation_id)
      .order('created_at', { ascending: true })
      .limit(20) // Limit context window

    if (historyError) {
      throw new Error('Failed to fetch conversation history')
    }

    // Prepare messages for OpenAI API
    const openaiMessages = messages.map(msg => ({
      role: msg.role,
      content: msg.content
    }))

    // Call OpenAI API with streaming
    const openaiResponse = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${Deno.env.get('OPENAI_API_KEY')}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model,
        messages: openaiMessages,
        stream: true,
        max_tokens: 1000,
        temperature: 0.7,
      }),
    })

    if (!openaiResponse.ok) {
      const error = await openaiResponse.text()
      throw new Error(`OpenAI API error: ${error}`)
    }

    // Create encoder for streaming response
    const encoder = new TextEncoder()
    let assistantResponse = ''
    let tokenCount = 0

    // Stream the response
    const stream = new ReadableStream({
      async start(controller) {
        const reader = openaiResponse.body!.getReader()
        
        try {
          while (true) {
            const { done, value } = await reader.read()
            if (done) break

            const chunk = new TextDecoder().decode(value)
            const lines = chunk.split('\n')

            for (const line of lines) {
              if (line.startsWith('data: ')) {
                const data = line.slice(6)
                if (data === '[DONE]') {
                  // Save assistant message to database
                  const { data: assistantMessage, error: saveError } = await supabaseClient
                    .from('messages')
                    .insert({
                      conversation_id,
                      role: 'assistant',
                      content: assistantResponse
                    })
                    .select()
                    .single()

                  if (!saveError && assistantMessage) {
                    // Track usage
                    await trackUsage(supabaseClient, user.id, model, tokenCount)
                  }

                  controller.enqueue(encoder.encode(`data: {"done": true}\n\n`))
                  controller.close()
                  return
                }

                try {
                  const parsed = JSON.parse(data)
                  const content = parsed.choices[0]?.delta?.content || ''
                  
                  if (content) {
                    assistantResponse += content
                    tokenCount += content.split(' ').length // Rough token estimation
                    
                    const responseData = {
                      content: content,
                      message_id: assistantMessage?.id || null
                    }
                    
                    controller.enqueue(encoder.encode(`data: ${JSON.stringify(responseData)}\n\n`))
                  }
                } catch (e) {
                  // Skip invalid JSON
                }
              }
            }
          }
        } catch (error) {
          controller.error(error)
        } finally {
          reader.releaseLock()
        }
      },
    })

    return new Response(stream, {
      headers: {
        ...corsHeaders,
        'Content-Type': 'text/plain',
        'Cache-Control': 'no-cache',
        'Connection': 'keep-alive',
      },
    })

  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  }
})

async function checkRateLimits(supabase: any, userId: string) {
  const now = new Date()
  const oneHourAgo = new Date(now.getTime() - 60 * 60 * 1000)
  const oneDayAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000)

  // Check hourly limit
  const { count: hourlyCount, error: hourlyError } = await supabase
    .from('usage_stats')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', userId)
    .gte('created_at', oneHourAgo.toISOString())

  if (hourlyError) {
    return { allowed: false, retryAfter: 60 }
  }

  if (hourlyCount && hourlyCount >= 10) { // 10 requests per hour
    return { allowed: false, retryAfter: 60 }
  }

  // Check daily limit
  const { count: dailyCount, error: dailyError } = await supabase
    .from('usage_stats')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', userId)
    .gte('created_at', oneDayAgo.toISOString())

  if (dailyError) {
    return { allowed: false, retryAfter: 1440 }
  }

  if (dailyCount && dailyCount >= 100) { // 100 requests per day
    return { allowed: false, retryAfter: 1440 }
  }

  return { allowed: true, retryAfter: 0 }
}

async function trackUsage(supabase: any, userId: string, model: string, tokenCount: number) {
  try {
    await supabase.from('usage_stats').insert({
      user_id: userId,
      model,
      tokens_used: tokenCount
    })
  } catch (error) {
    console.error('Failed to track usage:', error)
  }
}