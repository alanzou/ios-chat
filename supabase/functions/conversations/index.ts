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

    const url = new URL(req.url)
    const pathParts = url.pathname.split('/')
    const conversationId = pathParts[pathParts.length - 1]

    switch (req.method) {
      case 'GET':
        return await getConversations(supabaseClient, user.id)
      
      case 'POST':
        return await createConversation(supabaseClient, user.id, req)
      
      case 'DELETE':
        if (conversationId && conversationId !== 'conversations') {
          return await deleteConversation(supabaseClient, user.id, conversationId)
        }
        throw new Error('Conversation ID required for deletion')
      
      default:
        throw new Error(`Method ${req.method} not allowed`)
    }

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

async function getConversations(supabase: any, userId: string) {
  const { data, error } = await supabase
    .from('conversations')
    .select(`
      *,
      messages(count)
    `)
    .eq('user_id', userId)
    .order('updated_at', { ascending: false })

  if (error) {
    throw new Error(`Failed to fetch conversations: ${error.message}`)
  }

  return new Response(
    JSON.stringify({ conversations: data }),
    {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    }
  )
}

async function createConversation(supabase: any, userId: string, req: Request) {
  const { title } = await req.json()

  const { data, error } = await supabase
    .from('conversations')
    .insert({
      user_id: userId,
      title: title || 'New Conversation'
    })
    .select()
    .single()

  if (error) {
    throw new Error(`Failed to create conversation: ${error.message}`)
  }

  return new Response(
    JSON.stringify({ conversation: data }),
    {
      status: 201,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    }
  )
}

async function deleteConversation(supabase: any, userId: string, conversationId: string) {
  // Verify ownership first
  const { data: conversation, error: verifyError } = await supabase
    .from('conversations')
    .select('id')
    .eq('id', conversationId)
    .eq('user_id', userId)
    .single()

  if (verifyError || !conversation) {
    throw new Error('Conversation not found or access denied')
  }

  // Delete conversation (cascade will delete messages)
  const { error } = await supabase
    .from('conversations')
    .delete()
    .eq('id', conversationId)

  if (error) {
    throw new Error(`Failed to delete conversation: ${error.message}`)
  }

  return new Response(
    JSON.stringify({ message: 'Conversation deleted successfully' }),
    {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    }
  )
}