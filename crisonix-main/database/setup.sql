-- Create user_profiles table
CREATE TABLE IF NOT EXISTS user_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role VARCHAR(50) NOT NULL CHECK (role IN ('volunteer', 'ngo', 'admin')),
  full_name VARCHAR(255),
  email VARCHAR(255) UNIQUE NOT NULL,
  phone_number VARCHAR(20),
  profile_picture_url TEXT,
  bio TEXT,
  location VARCHAR(255),
  latitude FLOAT,
  longitude FLOAT,
  is_verified BOOLEAN DEFAULT FALSE,
  verification_date TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create volunteers table
CREATE TABLE IF NOT EXISTS volunteers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES user_profiles(id) ON DELETE CASCADE,
  skills TEXT[] DEFAULT ARRAY[]::TEXT[],
  availability TEXT,
  emergency_contact_name VARCHAR(255),
  emergency_contact_phone VARCHAR(20),
  certifications TEXT[],
  experience_years INTEGER,
  background_check_completed BOOLEAN DEFAULT FALSE,
  background_check_date TIMESTAMP,
  languages TEXT[] DEFAULT ARRAY[]::TEXT[],
  transport_available BOOLEAN DEFAULT FALSE,
  service_area VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create ngos table
CREATE TABLE IF NOT EXISTS ngos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES user_profiles(id) ON DELETE CASCADE,
  organization_name VARCHAR(255) NOT NULL,
  registration_number VARCHAR(100) UNIQUE,
  ngo_type VARCHAR(100),
  focus_areas TEXT[] DEFAULT ARRAY[]::TEXT[],
  established_year INTEGER,
  website_url TEXT,
  phone_number VARCHAR(20),
  address TEXT,
  city VARCHAR(100),
  state VARCHAR(100),
  postal_code VARCHAR(20),
  latitude FLOAT,
  longitude FLOAT,
  employees_count INTEGER,
  volunteers_count INTEGER,
  annual_budget DECIMAL(15, 2),
  bank_account_verified BOOLEAN DEFAULT FALSE,
  documents TEXT[],
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create help_requests table
CREATE TABLE IF NOT EXISTS help_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  category VARCHAR(100) NOT NULL,
  priority VARCHAR(50) CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  status VARCHAR(50) DEFAULT 'open' CHECK (status IN ('open', 'assigned', 'in_progress', 'completed', 'cancelled')),
  location VARCHAR(255) NOT NULL,
  latitude FLOAT,
  longitude FLOAT,
  required_skills TEXT[],
  required_volunteers_count INTEGER DEFAULT 1,
  estimated_duration VARCHAR(100),
  deadline TIMESTAMP,
  attachments TEXT[],
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP
);

-- Create help_request_assignments table
CREATE TABLE IF NOT EXISTS help_request_assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  help_request_id UUID NOT NULL REFERENCES help_requests(id) ON DELETE CASCADE,
  volunteer_id UUID NOT NULL REFERENCES volunteers(id) ON DELETE CASCADE,
  assignment_status VARCHAR(50) DEFAULT 'pending' CHECK (assignment_status IN ('pending', 'accepted', 'rejected', 'completed', 'cancelled')),
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  accepted_at TIMESTAMP,
  rejected_at TIMESTAMP,
  completion_notes TEXT,
  rating FLOAT CHECK (rating >= 1 AND rating <= 5),
  feedback TEXT,
  completed_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX idx_volunteers_user_id ON volunteers(user_id);
CREATE INDEX idx_ngos_user_id ON ngos(user_id);
CREATE INDEX idx_help_requests_user_id ON help_requests(user_id);
CREATE INDEX idx_help_requests_status ON help_requests(status);
CREATE INDEX idx_help_requests_category ON help_requests(category);
CREATE INDEX idx_help_requests_created_at ON help_requests(created_at DESC);
CREATE INDEX idx_help_request_assignments_help_request_id ON help_request_assignments(help_request_id);
CREATE INDEX idx_help_request_assignments_volunteer_id ON help_request_assignments(volunteer_id);
CREATE INDEX idx_help_request_assignments_status ON help_request_assignments(assignment_status);
CREATE INDEX idx_user_profiles_role ON user_profiles(role);
CREATE INDEX idx_user_profiles_location ON user_profiles(location);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at columns
CREATE TRIGGER update_user_profiles_updated_at
BEFORE UPDATE ON user_profiles
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_volunteers_updated_at
BEFORE UPDATE ON volunteers
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_ngos_updated_at
BEFORE UPDATE ON ngos
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_help_requests_updated_at
BEFORE UPDATE ON help_requests
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_help_request_assignments_updated_at
BEFORE UPDATE ON help_request_assignments
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE volunteers ENABLE ROW LEVEL SECURITY;
ALTER TABLE ngos ENABLE ROW LEVEL SECURITY;
ALTER TABLE help_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE help_request_assignments ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for user_profiles
CREATE POLICY "Users can view their own profile"
ON user_profiles
FOR SELECT
TO authenticated
USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
ON user_profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = id);

-- Create RLS policies for volunteers
CREATE POLICY "Users can view their own volunteer profile"
ON volunteers
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Users can update their own volunteer profile"
ON volunteers
FOR UPDATE
TO authenticated
USING (user_id = auth.uid());

-- Create RLS policies for ngos
CREATE POLICY "Users can view their own NGO profile"
ON ngos
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Users can update their own NGO profile"
ON ngos
FOR UPDATE
TO authenticated
USING (user_id = auth.uid());

-- Create RLS policies for help_requests
CREATE POLICY "Users can view their own help requests"
ON help_requests
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Users can create help requests"
ON help_requests
FOR INSERT
TO authenticated
WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can update their own help requests"
ON help_requests
FOR UPDATE
TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Volunteers can view available help requests"
ON help_requests
FOR SELECT
TO authenticated
USING (status = 'open' OR status = 'assigned');

-- Create RLS policies for help_request_assignments
CREATE POLICY "Users can view their assignments"
ON help_request_assignments
FOR SELECT
TO authenticated
USING (
  volunteer_id = (SELECT id FROM volunteers WHERE user_id = auth.uid())
  OR help_request_id IN (SELECT id FROM help_requests WHERE user_id = auth.uid())
);

CREATE POLICY "Volunteers can accept or reject assignments"
ON help_request_assignments
FOR UPDATE
TO authenticated
USING (
  volunteer_id = (SELECT id FROM volunteers WHERE user_id = auth.uid())
);
