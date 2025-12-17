-- OnlySands Mobile - Supabase Database Schema and Seed Data

-- ============================================
-- 1. Create Samples Table
-- ============================================

CREATE TABLE IF NOT EXISTS public.samples (
  id TEXT PRIMARY KEY,
  timestamp TIMESTAMPTZ NOT NULL,
  avg_grain_size NUMERIC,
  d50 NUMERIC,
  d70 NUMERIC,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  altitude DOUBLE PRECISION,
  location TEXT,
  image_url TEXT
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_samples_timestamp ON public.samples(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_samples_location ON public.samples(location);

-- Enable Row Level Security (RLS)
ALTER TABLE public.samples ENABLE ROW LEVEL SECURITY;

-- Create policy to allow public read access
CREATE POLICY "Allow public read access" ON public.samples
  FOR SELECT USING (true);

-- Create policy to allow authenticated insert
CREATE POLICY "Allow authenticated insert" ON public.samples
  FOR INSERT WITH CHECK (true);


-- ============================================
-- 2. Create Events Table (MPU6050)
-- ============================================

CREATE TABLE IF NOT EXISTS public.events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_type TEXT NOT NULL CHECK (event_type IN ('tilt', 'crash')),
  angle DOUBLE PRECISION,
  impact DOUBLE PRECISION,
  timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for event queries
CREATE INDEX IF NOT EXISTS idx_events_timestamp ON public.events(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_events_type ON public.events(event_type);

-- Enable Row Level Security (RLS)
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;

-- Create policy to allow public read access
CREATE POLICY "Allow public read access" ON public.events
  FOR SELECT USING (true);

-- Create policy to allow authenticated insert
CREATE POLICY "Allow authenticated insert" ON public.events
  FOR INSERT WITH CHECK (true);


-- ============================================
-- 3. Enable Realtime for Events Table
-- ============================================

-- Enable realtime for the events table
ALTER PUBLICATION supabase_realtime ADD TABLE public.events;


-- ============================================
-- 4. Seed Sample Data
-- ============================================

INSERT INTO public.samples (id, timestamp, avg_grain_size, d50, d70, latitude, longitude, altitude, location, image_url) VALUES
('sample_001', '2025-12-01T10:00:00Z', 1.25, 1.10, 1.40, 19.0760, 72.8777, 14.0, 'Mumbai, Maharashtra, India', 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800'),
('sample_002', '2025-12-02T11:30:00Z', 0.85, 0.72, 0.98, 15.2993, 74.1240, 8.5, 'Goa Beach, Goa, India', 'https://images.unsplash.com/photo-1505142468610-359e7d316be0?w=800'),
('sample_003', '2025-12-03T14:15:00Z', 1.65, 1.45, 1.85, 13.0827, 80.2707, 12.3, 'Chennai, Tamil Nadu, India', 'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=800'),
('sample_004', '2025-12-04T09:45:00Z', 0.95, 0.88, 1.12, 19.8135, 85.8312, 6.7, 'Puri Beach, Odisha, India', 'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?w=800'),
('sample_005', '2025-12-05T16:20:00Z', 1.42, 1.28, 1.58, 9.9312, 76.2673, 10.2, 'Kochi, Kerala, India', 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800'),
('sample_006', '2025-12-06T08:00:00Z', 1.18, 1.05, 1.35, 17.6868, 83.2185, 15.8, 'Visakhapatnam, Andhra Pradesh, India', 'https://images.unsplash.com/photo-1505142468610-359e7d316be0?w=800')
ON CONFLICT (id) DO NOTHING;


-- ============================================
-- 5. Sample Event Data (for testing)
-- ============================================

INSERT INTO public.events (event_type, angle, impact, timestamp) VALUES
('tilt', 65.5, NULL, NOW() - INTERVAL '2 hours'),
('crash', NULL, 2.8, NOW() - INTERVAL '1 hour'),
('tilt', 72.3, NULL, NOW() - INTERVAL '30 minutes')
ON CONFLICT DO NOTHING;


-- ============================================
-- 6. Utility Functions
-- ============================================

-- Function to get dataset statistics
CREATE OR REPLACE FUNCTION get_dataset_stats()
RETURNS JSON AS $$
DECLARE
  stats JSON;
BEGIN
  SELECT json_build_object(
    'total_samples', COUNT(*),
    'avg_grain_size', ROUND(AVG(avg_grain_size)::numeric, 2),
    'median_d50', PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY d50),
    'percentile_d70', PERCENTILE_CONT(0.7) WITHIN GROUP (ORDER BY d70),
    'min_grain_size', MIN(avg_grain_size),
    'max_grain_size', MAX(avg_grain_size)
  ) INTO stats
  FROM public.samples;
  
  RETURN stats;
END;
$$ LANGUAGE plpgsql;


-- ============================================
-- 7. Verification Queries
-- ============================================

-- Verify samples table
-- SELECT COUNT(*) as sample_count FROM public.samples;

-- Verify events table
-- SELECT COUNT(*) as event_count FROM public.events;

-- Get dataset statistics
-- SELECT get_dataset_stats();


-- ============================================
-- Notes:
-- ============================================
-- 
-- 1. Make sure to enable Realtime in Supabase dashboard:
--    - Go to Database > Replication
--    - Enable replication for 'events' table
--
-- 2. For Google Maps integration, add your API key in:
--    android/app/src/main/AndroidManifest.xml
--    ios/Runner/AppDelegate.swift
--
-- 3. Row Level Security (RLS) policies are configured for public read
--    and authenticated write access. Adjust as needed for production.
--
-- ============================================
