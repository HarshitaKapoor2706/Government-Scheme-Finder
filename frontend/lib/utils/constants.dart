// Android USB debugging: run adb reverse tcp:8080 tcp:8080 on your PC.
// Or supply your PC's LAN IP with --dart-define=API_BASE_URL=http://IP:8080.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL', defaultValue: 'http://127.0.0.1:8080',
);

// Change these paths if your Swagger uses different endpoint names.
const profilePath = '/api/users/profile';
const recommendationPath = '/api/recommendations';
const filterPath = '/api/schemes/filter';

const states = [
  'Andaman and Nicobar Islands', 'Andhra Pradesh', 'Arunachal Pradesh',
  'Assam', 'Bihar', 'Chandigarh', 'Chhattisgarh',
  'Dadra & Nagar Haveli and Daman & Diu', 'Delhi', 'Goa', 'Gujarat',
  'Haryana', 'Himachal Pradesh', 'Jammu and Kashmir', 'Jharkhand',
  'Karnataka', 'Kerala', 'Ladakh', 'Lakshadweep', 'Madhya Pradesh',
  'Maharashtra', 'Manipur', 'Meghalaya', 'Mizoram', 'Nagaland',
  'Odisha', 'Puducherry', 'Punjab', 'Rajasthan', 'Sikkim',
  'Tamil Nadu', 'Telangana', 'Tripura', 'Uttar Pradesh',
  'Uttarakhand', 'West Bengal',
];
const categories = [
  'Agriculture,Rural & Environment', 'Banking,Financial Services and Insurance',
  'Business & Entrepreneurship', 'Education & Learning', 'Health & Wellness',
  'Science, IT & Communications', 'Skills & Employment',
  'Social welfare & Empowerment', 'Sports & Culture',
  'Transport & Infrastructure', 'Utility & Sanitation', 'Women and Child',
];
