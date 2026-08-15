-- ============================================================
-- SkillMatch AI — DEVELOPMENT SEED DATA
-- These are DEMO / DEVELOPMENT records only. They are NOT real
-- users, employers, or jobs. Do not use in production.
-- Run AFTER schema.sql:
--   mysql -u root -p skillmatch_ai < seed.sql
-- ============================================================

INSERT INTO roles (name) VALUES ('job_seeker'), ('employer'), ('admin')
  ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO job_categories (name) VALUES
  ('Software Development'), ('Data & Analytics'), ('Customer Support'),
  ('Sales & Marketing'), ('Manufacturing'), ('Retail'), ('Healthcare'),
  ('Education'), ('Agriculture'), ('Logistics')
  ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO skills (name) VALUES
  ('Python'), ('Flutter'), ('Dart'), ('SQL'), ('MySQL'), ('Flask'),
  ('Communication'), ('Tamil Typing'), ('Excel'), ('Customer Service'),
  ('Machine Learning'), ('Data Entry'), ('Tailoring'), ('Driving'),
  ('Accounting'), ('React'), ('JavaScript'), ('Nursing'), ('Teaching')
  ON DUPLICATE KEY UPDATE name = VALUES(name);

-- job seeker: mobile 8122017784, use DEV OTP mode to log in
INSERT INTO users (mobile_number, email, full_name, preferred_language, is_verified)
VALUES ('8122017784', 'demo.seeker@example.dev', 'Job Seeker (Nivi)', 'en', 1);
SET @seeker_id = LAST_INSERT_ID();
INSERT INTO user_roles (user_id, role_id) SELECT @seeker_id, id FROM roles WHERE name='job_seeker';
INSERT INTO user_profiles (user_id, location_text, latitude, longitude, preferred_category,
  preferred_salary_min, preferred_salary_max, preferred_distance_km, employment_type, work_mode, languages)
VALUES (@seeker_id, 'Chennai, Tamil Nadu', 13.0827, 80.2707, 'Software Development',
  20000, 45000, 25, 'full_time', 'onsite', 'en,ta');
INSERT INTO user_skills (user_id, skill_id, proficiency)
  SELECT @seeker_id, id, 'intermediate' FROM skills WHERE name IN ('Python','Flutter','SQL','Communication');
INSERT INTO safety_preferences (user_id, max_travel_distance_km, verified_employers_only, preferred_work_area)
VALUES (@seeker_id, 15, 1, 'Chennai Central / T. Nagar');

-- DEMO employer: mobile 9999900002
INSERT INTO users (mobile_number, email, full_name, preferred_language, is_verified)
VALUES ('9999900002', 'demo.employer@example.dev', 'Demo Employer (DEV)', 'en', 1);
SET @employer_user_id = LAST_INSERT_ID();
INSERT INTO user_roles (user_id, role_id) SELECT @employer_user_id, id FROM roles WHERE name='employer';
INSERT INTO companies (name, website, description) VALUES
  ('Demo Tech Solutions (DEV)', 'https://example.dev', 'Demo company for development/testing only.');
SET @company_id = LAST_INSERT_ID();
INSERT INTO employers (user_id, company_id, designation, verification_status)
VALUES (@employer_user_id, @company_id, 'HR Manager', 'verified');
SET @employer_id = LAST_INSERT_ID();

-- DEMO admin: mobile 9999900003
INSERT INTO users (mobile_number, email, full_name, preferred_language, is_verified)
VALUES ('9999900003', 'demo.admin@example.dev', 'Demo Admin (DEV)', 'en', 1);
SET @admin_id = LAST_INSERT_ID();
INSERT INTO user_roles (user_id, role_id) SELECT @admin_id, id FROM roles WHERE name='admin';

-- DEMO jobs
INSERT INTO jobs (employer_id, company_id, category_id, title, description, required_skills,
  required_education, required_experience_years, salary_min, salary_max, employment_type, work_mode,
  location_text, latitude, longitude, status, review_status, closing_date)
VALUES
(@employer_id, @company_id, (SELECT id FROM job_categories WHERE name='Software Development'),
 'Junior Flutter Developer',
 'Build and maintain mobile features for our demo employment platform. Work with a small team on real product features.',
 'Flutter, Dart, SQL', 'B.Sc/B.E Computer Science', 0.5, 22000, 32000, 'full_time', 'onsite',
 'Chennai, Tamil Nadu', 13.0850, 80.2101, 'active', 'genuine', DATE_ADD(CURDATE(), INTERVAL 45 DAY)),

(@employer_id, @company_id, (SELECT id FROM job_categories WHERE name='Data & Analytics'),
 'Data Entry & Reporting Assistant',
 'Handle data entry, basic Excel reporting, and coordinate with the operations team. Good for freshers.',
 'Excel, Data Entry, Communication', '12th Pass / Diploma', 0, 15000, 20000, 'full_time', 'onsite',
 'Chennai, Tamil Nadu', 13.0674, 80.2376, 'active', 'genuine', DATE_ADD(CURDATE(), INTERVAL 30 DAY)),

(@employer_id, @company_id, (SELECT id FROM job_categories WHERE name='Customer Support'),
 'Customer Support Executive (Tamil/English)',
 'Handle customer queries over phone and chat in Tamil and English. Immediate joiners preferred.',
 'Communication, Tamil Typing, Customer Service', '12th Pass', 1, 18000, 25000, 'full_time', 'onsite',
 'Coimbatore, Tamil Nadu', 11.0168, 76.9558, 'active', 'genuine', DATE_ADD(CURDATE(), INTERVAL 20 DAY));

-- Link job skills
INSERT INTO job_skills (job_id, skill_id)
SELECT j.id, s.id FROM jobs j JOIN skills s ON s.name IN ('Flutter','Dart','SQL')
WHERE j.title = 'Junior Flutter Developer';
