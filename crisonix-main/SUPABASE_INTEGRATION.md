# Supabase Integration Guide

## Quick Start

### 1. Wrap Your App with AuthProvider

Update your `main.jsx`:

```javascript
import { AuthProvider } from '@/utils/supabase/AuthContext'
import App from './App'

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <AuthProvider>
      <App />
    </AuthProvider>
  </React.StrictMode>
)
```

### 2. Use Auth in Your Components

```javascript
import { useAuthContext } from '@/utils/supabase/AuthContext'

export function MyComponent() {
  const { user, userProfile, userRole, isAuthenticated } = useAuthContext()

  if (!isAuthenticated) {
    return <div>Please log in</div>
  }

  return (
    <div>
      <h1>Welcome, {userProfile?.full_name}</h1>
      <p>Role: {userRole}</p>
    </div>
  )
}
```

## Integration with Existing Components

### Update Login Component

Your [src/features/auth/pages/Login.jsx](src/features/auth/pages/Login.jsx) should:

```javascript
import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { signIn } from '@/utils/supabase/database'

export function Login() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')
  const navigate = useNavigate()

  const handleLogin = async (e) => {
    e.preventDefault()
    setError('')

    try {
      const { data, error } = await signIn(email, password)

      if (error) {
        setError(error.message)
        return
      }

      navigate('/dashboard')
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <form onSubmit={handleLogin}>
      <input
        type="email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        placeholder="Email"
        required
      />
      <input
        type="password"
        value={password}
        onChange={(e) => setPassword(e.target.value)}
        placeholder="Password"
        required
      />
      {error && <p className="error">{error}</p>}
      <button type="submit">Login</button>
    </form>
  )
}
```

### Update Register Component

Your [src/features/auth/pages/Register.jsx](src/features/auth/pages/Register.jsx) should:

```javascript
import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { signUp, createUserProfile, createVolunteerProfile } from '@/utils/supabase/database'

export function Register() {
  const [formData, setFormData] = useState({
    email: '',
    password: '',
    fullName: '',
    location: '',
    skills: []
  })
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const navigate = useNavigate()

  const handleRegister = async (e) => {
    e.preventDefault()
    setError('')
    setLoading(true)

    try {
      // Sign up user
      const { data: signUpData, error: signUpError } = await signUp(
        formData.email,
        formData.password,
        { role: 'volunteer' }
      )

      if (signUpError) throw signUpError

      // Create user profile
      const { error: profileError } = await createUserProfile(signUpData.user.id, {
        full_name: formData.fullName,
        email: formData.email,
        role: 'volunteer',
        location: formData.location
      })

      if (profileError) throw profileError

      // Create volunteer profile
      const { error: volunteerError } = await createVolunteerProfile(
        signUpData.user.id,
        { skills: formData.skills }
      )

      if (volunteerError) throw volunteerError

      navigate('/confirm-email')
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  return (
    <form onSubmit={handleRegister}>
      {/* Your form fields */}
      {error && <p className="error">{error}</p>}
      <button type="submit" disabled={loading}>
        {loading ? 'Creating Account...' : 'Create Account'}
      </button>
    </form>
  )
}
```

### Create Help Request Integration

For [src/features/home/components/FeatureSection.jsx](src/features/home/components/FeatureSection.jsx):

```javascript
import { useState } from 'react'
import { useAuthContext } from '@/utils/supabase/AuthContext'
import { createHelpRequest } from '@/utils/supabase/database'

export function HelpRequestForm() {
  const { user, userRole } = useAuthContext()
  const [formData, setFormData] = useState({
    title: '',
    description: '',
    category: 'emergency',
    priority: 'high',
    location: '',
    volunteersNeeded: 1
  })
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  const handleCreateRequest = async (e) => {
    e.preventDefault()

    if (!user) {
      setError('Please log in first')
      return
    }

    if (userRole === 'volunteer') {
      setError('Only users can create help requests')
      return
    }

    setLoading(true)

    try {
      const { data, error: dbError } = await createHelpRequest({
        user_id: user.id,
        title: formData.title,
        description: formData.description,
        category: formData.category,
        priority: formData.priority,
        location: formData.location,
        required_volunteers_count: formData.volunteersNeeded
      })

      if (dbError) throw dbError

      alert('Help request created successfully!')
      setFormData({
        title: '',
        description: '',
        category: 'emergency',
        priority: 'high',
        location: '',
        volunteersNeeded: 1
      })
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  return (
    <form onSubmit={handleCreateRequest}>
      <input
        type="text"
        value={formData.title}
        onChange={(e) => setFormData({ ...formData, title: e.target.value })}
        placeholder="Help Request Title"
        required
      />
      <textarea
        value={formData.description}
        onChange={(e) => setFormData({ ...formData, description: e.target.value })}
        placeholder="Describe what you need help with"
        required
      />
      <select
        value={formData.category}
        onChange={(e) => setFormData({ ...formData, category: e.target.value })}
      >
        <option>emergency</option>
        <option>disaster-relief</option>
        <option>community-support</option>
        <option>medical</option>
        <option>other</option>
      </select>
      {error && <p className="error">{error}</p>}
      <button type="submit" disabled={loading}>
        {loading ? 'Creating...' : 'Create Help Request'}
      </button>
    </form>
  )
}
```

## Protected Routes

Update [src/components/ProtectedRoute.jsx](src/components/ProtectedRoute.jsx):

```javascript
import { Navigate } from 'react-router-dom'
import { useAuthContext } from '@/utils/supabase/AuthContext'

export function ProtectedRoute({ children, requiredRole = null }) {
  const { isAuthenticated, userRole, loading } = useAuthContext()

  if (loading) {
    return <div>Loading...</div>
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />
  }

  if (requiredRole && userRole !== requiredRole) {
    return <Navigate to="/" replace />
  }

  return children
}
```

## Data Flow Examples

### 1. Volunteer Views Available Help Requests

```javascript
import { useEffect, useState } from 'react'
import { useAuthContext } from '@/utils/supabase/AuthContext'
import { getHelpRequests } from '@/utils/supabase/database'

export function AvailableRequests() {
  const { userRole } = useAuthContext()
  const [requests, setRequests] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (userRole === 'volunteer') {
      loadRequests()
    }
  }, [userRole])

  const loadRequests = async () => {
    try {
      const { data, error } = await getHelpRequests({ status: 'open' })
      if (error) throw error
      setRequests(data || [])
    } catch (err) {
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  if (loading) return <div>Loading...</div>

  return (
    <div>
      {requests.map((request) => (
        <div key={request.id}>
          <h3>{request.title}</h3>
          <p>{request.description}</p>
          <p>Priority: {request.priority}</p>
          <p>Location: {request.location}</p>
        </div>
      ))}
    </div>
  )
}
```

### 2. Assign Volunteer to Request

```javascript
import { assignVolunteerToRequest, getVolunteerProfile } from '@/utils/supabase/database'
import { useAuthContext } from '@/utils/supabase/AuthContext'

export function RequestCard({ request }) {
  const { user } = useAuthContext()
  const [accepting, setAccepting] = useState(false)

  const handleAccept = async () => {
    setAccepting(true)
    try {
      const { data: volunteerProfile } = await getVolunteerProfile(user.id)
      
      if (!volunteerProfile) {
        alert('Please complete your volunteer profile first')
        return
      }

      const { data, error } = await assignVolunteerToRequest(
        request.id,
        volunteerProfile.id
      )

      if (error) throw error

      alert('Volunteering for this request!')
    } catch (err) {
      alert(`Error: ${err.message}`)
    } finally {
      setAccepting(false)
    }
  }

  return (
    <div>
      <h3>{request.title}</h3>
      <button onClick={handleAccept} disabled={accepting}>
        {accepting ? 'Accepting...' : 'Accept & Volunteer'}
      </button>
    </div>
  )
}
```

## Database Sync with Zustand Store

If you want to keep your Zustand stores synced with Supabase:

```javascript
// In your authStore.js
import create from 'zustand'
import { useAuthContext } from '@/utils/supabase/AuthContext'

export const useAuthStore = create((set) => {
  // Get auth context
  const { user, userProfile, userRole } = useAuthContext()

  return {
    user: user || null,
    userProfile: userProfile || null,
    userRole: userRole || null,
    setUser: (user) => set({ user }),
    setUserProfile: (profile) => set({ userProfile: profile }),
  }
})
```

## Testing

Before deploying:

1. ✅ Test user registration with volunteer and NGO roles
2. ✅ Test user login
3. ✅ Test creating help requests
4. ✅ Test volunteer accepting assignments
5. ✅ Test profile updates
6. ✅ Test RLS policies (permissions)
