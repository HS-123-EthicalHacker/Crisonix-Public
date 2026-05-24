import { supabase } from './client'

// Auth functions
export const signUp = async (email, password, userData) => {
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      data: userData,
    },
  })
  return { data, error }
}

export const signIn = async (email, password) => {
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password,
  })
  return { data, error }
}

export const signOut = async () => {
  const { error } = await supabase.auth.signOut()
  return { error }
}

export const getCurrentUser = async () => {
  const { data, error } = await supabase.auth.getUser()
  return { data, error }
}

// User profile functions
export const createUserProfile = async (userId, profileData) => {
  const { data, error } = await supabase
    .from('user_profiles')
    .insert([
      {
        id: userId,
        ...profileData,
      },
    ])
    .select()
  return { data, error }
}

export const getUserProfile = async (userId) => {
  const { data, error } = await supabase
    .from('user_profiles')
    .select('*')
    .eq('id', userId)
    .single()
  return { data, error }
}

export const updateUserProfile = async (userId, profileData) => {
  const { data, error } = await supabase
    .from('user_profiles')
    .update(profileData)
    .eq('id', userId)
    .select()
  return { data, error }
}

// Volunteer functions
export const createVolunteerProfile = async (userId, volunteerData) => {
  const { data, error } = await supabase
    .from('volunteers')
    .insert([
      {
        user_id: userId,
        ...volunteerData,
      },
    ])
    .select()
  return { data, error }
}

export const getVolunteerProfile = async (userId) => {
  const { data, error } = await supabase
    .from('volunteers')
    .select('*')
    .eq('user_id', userId)
    .single()
  return { data, error }
}

// NGO functions
export const createNGOProfile = async (userId, ngoData) => {
  const { data, error } = await supabase
    .from('ngos')
    .insert([
      {
        user_id: userId,
        ...ngoData,
      },
    ])
    .select()
  return { data, error }
}

export const getNGOProfile = async (userId) => {
  const { data, error } = await supabase
    .from('ngos')
    .select('*')
    .eq('user_id', userId)
    .single()
  return { data, error }
}

// Help Request functions
export const createHelpRequest = async (requestData) => {
  const { data, error } = await supabase
    .from('help_requests')
    .insert([requestData])
    .select()
  return { data, error }
}

export const getHelpRequests = async (filters = {}) => {
  let query = supabase.from('help_requests').select('*')

  if (filters.userId) {
    query = query.eq('user_id', filters.userId)
  }

  if (filters.status) {
    query = query.eq('status', filters.status)
  }

  if (filters.category) {
    query = query.eq('category', filters.category)
  }

  const { data, error } = await query.order('created_at', { ascending: false })
  return { data, error }
}

export const updateHelpRequest = async (requestId, updateData) => {
  const { data, error } = await supabase
    .from('help_requests')
    .update(updateData)
    .eq('id', requestId)
    .select()
  return { data, error }
}

export const getHelpRequestById = async (requestId) => {
  const { data, error } = await supabase
    .from('help_requests')
    .select('*')
    .eq('id', requestId)
    .single()
  return { data, error }
}

// Assignment functions (Volunteer to Help Request)
export const assignVolunteerToRequest = async (requestId, volunteerId) => {
  const { data, error } = await supabase
    .from('help_request_assignments')
    .insert([
      {
        help_request_id: requestId,
        volunteer_id: volunteerId,
      },
    ])
    .select()
  return { data, error }
}

export const getAssignmentsForVolunteer = async (volunteerId) => {
  const { data, error } = await supabase
    .from('help_request_assignments')
    .select(`
      *,
      help_request:help_requests(*)
    `)
    .eq('volunteer_id', volunteerId)
  return { data, error }
}

export const getAssignmentsForRequest = async (requestId) => {
  const { data, error } = await supabase
    .from('help_request_assignments')
    .select(`
      *,
      volunteer:volunteers(*)
    `)
    .eq('help_request_id', requestId)
  return { data, error }
}
