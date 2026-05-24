# Supabase Setup Guide for Crisonix

## Step 1: Environment Variables ✅
Your `.env.local` file has been created with your Supabase credentials:
- `VITE_SUPABASE_URL`: Your Supabase project URL
- `VITE_SUPABASE_PUBLISHABLE_KEY`: Your public API key

## Step 2: Create Database Tables

### Option A: Using Supabase Dashboard (Recommended)
1. Go to [Supabase Dashboard](https://app.supabase.com)
2. Select your project
3. Navigate to **SQL Editor**
4. Click **New query**
5. Copy the entire contents from `database/setup.sql`
6. Paste it into the SQL editor
7. Click **Run**

### Option B: Using psql (Command Line)
```bash
psql -h obefcebnuauiohznusxl.supabase.co -U postgres -d postgres -f database/setup.sql
```

## Step 3: Verify Tables Created
In Supabase Dashboard:
1. Go to **Table Editor**
2. Confirm you see these tables:
   - `user_profiles`
   - `volunteers`
   - `ngos`
   - `help_requests`
   - `help_request_assignments`

## Step 4: Install Dependencies ✅
Supabase JS client is already installed via `npm install @supabase/supabase-js`

## Database Schema Overview

### Tables Structure:

**user_profiles** - Base user information
- `id` (UUID): User ID from Supabase Auth
- `role`: 'volunteer', 'ngo', or 'admin'
- `full_name`, `email`, `phone_number`
- `location`, `latitude`, `longitude`
- `is_verified`, `is_active`

**volunteers** - Volunteer-specific data
- `user_id`: References user_profiles
- `skills`, `certifications`, `languages`
- `availability`, `service_area`
- `background_check_completed`
- Emergency contact information

**ngos** - NGO organization data
- `user_id`: References user_profiles
- `organization_name`, `registration_number`
- `focus_areas`, `ngo_type`
- Address and location data
- `employees_count`, `volunteers_count`, `annual_budget`

**help_requests** - Help/Aid requests from users
- `user_id`: Person requesting help
- `title`, `description`, `category`
- `priority`, `status` (open, assigned, in_progress, completed)
- `location`, `latitude`, `longitude`
- `required_skills`, `required_volunteers_count`
- `deadline`, `attachments`

**help_request_assignments** - Links volunteers to help requests
- `help_request_id`: References help_requests
- `volunteer_id`: References volunteers
- `assignment_status` (pending, accepted, rejected, completed)
- `rating`, `feedback`

## Usage Examples

### 1. User Sign Up (Volunteer)
```javascript
import { signUp, createUserProfile, createVolunteerProfile } from '@/utils/supabase/database'

const handleVolunteerSignUp = async (email, password, userData) => {
  // Create auth user
  const { data: authData, error: authError } = await signUp(email, password, {
    role: 'volunteer'
  })
  
  if (authError) throw authError
  
  // Create user profile
  const { data: profileData, error: profileError } = await createUserProfile(
    authData.user.id,
    {
      full_name: userData.fullName,
      email: email,
      role: 'volunteer',
      location: userData.location,
      latitude: userData.latitude,
      longitude: userData.longitude
    }
  )
  
  if (profileError) throw profileError
  
  // Create volunteer profile
  const { data: volunteerData, error: volunteerError } = await createVolunteerProfile(
    authData.user.id,
    {
      skills: userData.skills,
      availability: userData.availability,
      emergency_contact_name: userData.emergencyName,
      emergency_contact_phone: userData.emergencyPhone
    }
  )
  
  return { authData, profileData, volunteerData }
}
```

### 2. User Sign Up (NGO)
```javascript
import { signUp, createUserProfile, createNGOProfile } from '@/utils/supabase/database'

const handleNGOSignUp = async (email, password, ngoData) => {
  const { data: authData, error: authError } = await signUp(email, password, {
    role: 'ngo'
  })
  
  if (authError) throw authError
  
  const { data: profileData, error: profileError } = await createUserProfile(
    authData.user.id,
    {
      full_name: ngoData.organizationName,
      email: email,
      role: 'ngo',
      phone_number: ngoData.phoneNumber,
      location: ngoData.city
    }
  )
  
  const { data: ngoProfile, error: ngoError } = await createNGOProfile(
    authData.user.id,
    {
      organization_name: ngoData.organizationName,
      registration_number: ngoData.registrationNumber,
      ngo_type: ngoData.ngoType,
      focus_areas: ngoData.focusAreas,
      address: ngoData.address,
      city: ngoData.city,
      state: ngoData.state,
      postal_code: ngoData.postalCode
    }
  )
  
  return { authData, profileData, ngoProfile }
}
```

### 3. Create Help Request
```javascript
import { createHelpRequest } from '@/utils/supabase/database'

const handleCreateHelpRequest = async (userId, requestData) => {
  const { data, error } = await createHelpRequest({
    user_id: userId,
    title: requestData.title,
    description: requestData.description,
    category: requestData.category,
    priority: requestData.priority,
    location: requestData.location,
    latitude: requestData.latitude,
    longitude: requestData.longitude,
    required_skills: requestData.requiredSkills,
    required_volunteers_count: requestData.volunteersNeeded,
    deadline: requestData.deadline
  })
  
  return { data, error }
}
```

### 4. Get Available Help Requests for Volunteer
```javascript
import { getHelpRequests } from '@/utils/supabase/database'

const handleGetAvailableRequests = async () => {
  const { data, error } = await getHelpRequests({
    status: 'open'
  })
  
  return { data, error }
}
```

### 5. Assign Volunteer to Request
```javascript
import { assignVolunteerToRequest } from '@/utils/supabase/database'

const handleAssignVolunteer = async (requestId, volunteerId) => {
  const { data, error } = await assignVolunteerToRequest(requestId, volunteerId)
  
  return { data, error }
}
```

## Security Features Implemented

✅ **Row Level Security (RLS)** - Users can only access their own data
✅ **Authentication Integration** - Tables linked to Supabase Auth
✅ **Automatic Timestamps** - `created_at` and `updated_at` automatically managed
✅ **Indexes** - Performance optimized for common queries
✅ **Referential Integrity** - Foreign keys prevent orphaned records
✅ **Data Validation** - CHECK constraints for valid values

## Next Steps

1. **Run the SQL setup** in your Supabase dashboard
2. **Create authentication routes** in your React app
3. **Integrate with your components** using the database.js functions
4. **Test with sample data** through the Supabase dashboard
5. **Deploy** when ready

## Helpful Resources

- [Supabase Docs](https://supabase.com/docs)
- [Supabase Auth Docs](https://supabase.com/docs/guides/auth)
- [Supabase JavaScript Client](https://supabase.com/docs/reference/javascript/introduction)
