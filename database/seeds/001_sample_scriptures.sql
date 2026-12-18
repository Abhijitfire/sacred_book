-- Sacred Scroll: Sample Development Fixtures
-- NOTE: For production, import full licensed datasets from verified sources
-- (e.g. IIT Kanpur Gita Supersite, Vedabase, SriGranth, SikhiToTheMax)
-- after obtaining required distribution permissions and scholar review.

INSERT INTO scripture_languages (code, name, native_name, script_name) VALUES
  ('sa', 'Sanskrit', 'संस्कृतम्', 'Devanagari'),
  ('pa', 'Punjabi (Gurmukhi)', 'ਪੰਜਾਬੀ', 'Gurmukhi'),
  ('en', 'English', 'English', 'Latin'),
  ('hi', 'Hindi', 'हिन्दी', 'Devanagari'),
  ('bn', 'Bengali', 'বাংলা', 'Bengali')
ON CONFLICT (code) DO NOTHING;

INSERT INTO scriptures (slug, name, native_name, tradition, structure_type, description) VALUES
  (
    'bhagavad_gita',
    'Bhagavad Gita',
    'श्रीमद्भगवद्गीता',
    'Sanatana Dharma',
    'adhyaya_shloka',
    '700-verse dialogue between Sri Krishna and Arjuna organized into 18 Adhyayas.'
  ),
  (
    'sri_guru_granth_sahib',
    'Sri Guru Granth Sahib Ji',
    'ਸ੍ਰੀ ਗੁਰੂ ਗ੍ਰੰਥ ਸਾਹਿਬ ਜੀ',
    'Sikhism',
    'ang_raag_shabad_pankti',
    'The eternal Guru of the Sikhs, organized across 1430 Angs, Raags, Shabads, and Panktis.'
  )
ON CONFLICT (slug) DO NOTHING;
