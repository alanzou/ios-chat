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
    const userIdParam = pathParts[pathParts.length - 1]

    switch (req.method) {
      case 'GET':
        // Get usage stats for the authenticated user
        return await getUsageStats(supabaseClient, user.id)
      
      case 'POST':
        // Record usage (usually called by other functions)
        return await recordUsage(supabaseClient, req)
      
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

async function getUsageStats(supabase: any, userId: string) {
  const now = new Date()
  const oneDayAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000)
  const oneWeekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000)
  const oneMonthAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000)

  // Get daily usage
  const { data: dailyData, error: dailyError } = await supabase
    .from('usage_stats')
    .select('tokens_used, model, created_at')
    .eq('user_id', userId)
    .gte('created_at', oneDayAgo.toISOString())
    .order('created_at', { ascending: false })

  if (dailyError) {
    throw new Error(`Failed to fetch daily usage: ${dailyError.message}`)
  }

  // Get weekly usage
  const { data: weeklyData, error: weeklyError } = await supabase
    .from('usage_stats')
    .select('tokens_used, model, created_at')
    .eq('user_id', userId)
    .gte('created_at', oneWeekAgo.toISOString())

  if (weeklyError) {
    throw new Error(`Failed to fetch weekly usage: ${weeklyError.message}`)
  }

  // Get monthly usage
  const { data: monthlyData, error: monthlyError } = await supabase
    .from('usage_stats')
    .select('tokens_used, model, created_at')
    .eq('user_id', userId)
    .gte('created_at', oneMonthAgo.toISOString())

  if (monthlyError) {
    throw new Error(`Failed to fetch monthly usage: ${monthlyError.message}`)
  }

  // Calculate totals
  const dailyTotal = dailyData.reduce((sum, stat) => sum + stat.tokens_used, 0)
  const weeklyTotal = weeklyData.reduce((sum, stat) => sum + stat.tokens_used, 0)
  const monthlyTotal = monthlyData.reduce((sum, stat) => sum + stat.tokens_used, 0)

  // Get current limits
  const dailyLimit = 1000 // tokens per day
  const weeklyLimit = 7000 // tokens per week
  const monthlyLimit = 30000 // tokens per month

  return new Response(
    JSON.stringify({
      usage: {
        daily: {
          used: dailyTotal,
          limit: dailyLimit,
          percentage: Math.round((dailyTotal / dailyLimit) * 100),
          data: dailyData
        },
        weekly: {
          used: weeklyTotal,
          limit: weeklyLimit,
          percentage: Math.round((weeklyTotal / weeklyLimit) * 100),
          data: weeklyData
        },
        monthly: {
          used: monthlyTotal,
          limit: monthlyLimit,
          percentage: Math.round((monthlyTotal / monthlyLimit) * 100),
          data: monthlyData
        }
      }
    }),
    {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    }
  )
}

async function recordUsage(supabase: any, req: Request) {
  const { user_id, tokens_used, model } = await req.json()

  if (!user_id || !tokens_used || !model) {
    throw new Error('Missing required fields: user_id, tokens_used, model')
  }

  // Only service role can record usage
  const authHeader = req.headers.get('Authorization')
  if (!authHeader || !authHeader.includes('service_role')) {
    throw new Error('Only service role can record usage')
  }

  const { data, error } = await supabase
    .from('usage_stats')
    .insert({
      user_id,
      tokens_used,
      model
    })
    .select()
    .single()

  if (error) {
    throw new Error(`Failed to record usage: ${error.message}`)
  }

  return new Response(
    JSON.stringify({ usage_record: data }),
    {
      status: 201,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    }
  )
}