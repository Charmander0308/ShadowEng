-- ============================================================
-- SHADOWENG DB 덤프 (SSAFY S14P21A306 평가용)
-- DB: PostgreSQL
-- 실행: psql -U <user> -d <dbname> -f dump.sql
--      또는 psql 접속 후 \i /경로/dump.sql
-- ============================================================

-- ------------------------------------------------------------
-- 초기화 (FK 역순)
-- ------------------------------------------------------------
TRUNCATE TABLE
    week_sentences, reports, evaluations, bookmarks,
    sentences, study_sessions, attendance_logs,
    daily_best_records, game_records, user_game_profiles,
    daily_game_sentences, game_sentences,
    users, videos
CASCADE;

-- ============================================================
-- 1. users (더미 30명 + 데모 유저 1명)
-- ============================================================
INSERT INTO users (id, email, nickname, provider, provider_id, visited_count, created_at, updated_at)
VALUES
  (1,  'user01@mail.com', '새벽세시공부',   'KAKAO', 'kakao-001', 12, NOW(), NOW()),
  (2,  'user02@mail.com', '영어정복자',     'KAKAO', 'kakao-002', 20, NOW(), NOW()),
  (3,  'user03@mail.com', '발음천재됩니다', 'KAKAO', 'kakao-003', 15, NOW(), NOW()),
  (4,  'user04@mail.com', '쉐도잉달인',     'KAKAO', 'kakao-004', 18, NOW(), NOW()),
  (5,  'user05@mail.com', '스피킹마스터',   'KAKAO', 'kakao-005', 22, NOW(), NOW()),
  (6,  'user06@mail.com', '원어민목표',     'KAKAO', 'kakao-006', 10, NOW(), NOW()),
  (7,  'user07@mail.com', '매일따라읽기',   'KAKAO', 'kakao-007', 25, NOW(), NOW()),
  (8,  'user08@mail.com', '발음교정완료',   'KAKAO', 'kakao-008', 17, NOW(), NOW()),
  (9,  'user09@mail.com', '영어에진심',     'KAKAO', 'kakao-009', 14, NOW(), NOW()),
  (10, 'user10@mail.com', '미드영어공부',   'KAKAO', 'kakao-010', 19, NOW(), NOW()),
  (11, 'user11@mail.com', '따라말하기왕',   'KAKAO', 'kakao-011',  9, NOW(), NOW()),
  (12, 'user12@mail.com', '하루한문장씩',   'KAKAO', 'kakao-012', 11, NOW(), NOW()),
  (13, 'user13@mail.com', '영어왕되는중',   'KAKAO', 'kakao-013',  8, NOW(), NOW()),
  (14, 'user14@mail.com', '발음좋은사람',   'KAKAO', 'kakao-014', 13, NOW(), NOW()),
  (15, 'user15@mail.com', '스피킹연습생',   'KAKAO', 'kakao-015',  7, NOW(), NOW()),
  (16, 'user16@mail.com', '공부하는직장인', 'KAKAO', 'kakao-016', 16, NOW(), NOW()),
  (17, 'user17@mail.com', '영어일기쓰기',   'KAKAO', 'kakao-017',  6, NOW(), NOW()),
  (18, 'user18@mail.com', '원어민처럼말해', 'KAKAO', 'kakao-018', 10, NOW(), NOW()),
  (19, 'user19@mail.com', '쉐도잉입문자',   'KAKAO', 'kakao-019',  5, NOW(), NOW()),
  (20, 'user20@mail.com', '발음개선중',     'KAKAO', 'kakao-020',  8, NOW(), NOW()),
  (21, 'user21@mail.com', '영어초보탈출',   'KAKAO', 'kakao-021',  4, NOW(), NOW()),
  (22, 'user22@mail.com', '따라읽기시작',   'KAKAO', 'kakao-022',  3, NOW(), NOW()),
  (23, 'user23@mail.com', '오늘도한마디',   'KAKAO', 'kakao-023',  5, NOW(), NOW()),
  (24, 'user24@mail.com', '영어공부기록',   'KAKAO', 'kakao-024',  2, NOW(), NOW()),
  (25, 'user25@mail.com', '발음연습중',     'KAKAO', 'kakao-025',  4, NOW(), NOW()),
  (26, 'user26@mail.com', '스피킹도전',     'KAKAO', 'kakao-026',  3, NOW(), NOW()),
  (27, 'user27@mail.com', '영어배우는중',   'KAKAO', 'kakao-027',  2, NOW(), NOW()),
  (28, 'user28@mail.com', '따라하기연습',   'KAKAO', 'kakao-028',  1, NOW(), NOW()),
  (29, 'user29@mail.com', '영어첫걸음',     'KAKAO', 'kakao-029',  2, NOW(), NOW()),
  (30, 'user30@mail.com', '발음입문자',     'KAKAO', 'kakao-030',  1, NOW(), NOW()),
  -- 데모 유저 (id=31)
  (31, 'demo@mail.com',   '섀도잉고수',     'KAKAO', 'kakao-031', 15, NOW(), NOW());

SELECT setval(pg_get_serial_sequence('users', 'id'), GREATEST((SELECT MAX(id) FROM users), 31));

-- ============================================================
-- 2. videos
-- ⚠️ 실제 서비스 시 EC2 DB의 video_id 값으로 교체 필요
-- ============================================================
INSERT INTO videos (video_id, title, embed_url, thumbnail_url, duration, channel_title, created_at)
VALUES
  ('demo_vid_01', 'English Pronunciation: Daily Conversations',
   'https://www.youtube.com/embed/demo_vid_01',
   'https://img.youtube.com/vi/demo_vid_01/hqdefault.jpg',
   720, 'ShadowEng Channel', NOW()),
  ('demo_vid_02', 'American English Shadowing Practice',
   'https://www.youtube.com/embed/demo_vid_02',
   'https://img.youtube.com/vi/demo_vid_02/hqdefault.jpg',
   540, 'ShadowEng Channel', NOW()),
  ('demo_vid_03', 'Everyday English Expressions',
   'https://www.youtube.com/embed/demo_vid_03',
   'https://img.youtube.com/vi/demo_vid_03/hqdefault.jpg',
   600, 'ShadowEng Channel', NOW())
ON CONFLICT (video_id) DO NOTHING;

-- ============================================================
-- 3. study_sessions (user 31 — 3개 세션)
-- ============================================================
INSERT INTO study_sessions (id, user_id, video_id, start_sec, end_sec, status, cycle_count, is_reviewing, name, created_at, updated_at)
VALUES
  -- 세션 1: 완료 (리포트 생성됨)
  (1001, 31, 'demo_vid_01', 10.0, 70.0, 'COMPLETED', 1, false, '데일리 대화 연습', '2026-03-01 09:00:00', '2026-03-10 11:00:00'),
  -- 세션 2: 완료 (리포트 생성됨)
  (1002, 31, 'demo_vid_02',  5.0, 55.0, 'COMPLETED', 1, false, '미국 발음 연습',   '2026-03-11 09:00:00', '2026-03-20 15:00:00'),
  -- 세션 3: 진행 중
  (1003, 31, 'demo_vid_03', 20.0, 80.0, 'ACTIVE',    0, false, '일상 표현 마스터', '2026-03-21 10:00:00', '2026-03-29 21:00:00');

SELECT setval(pg_get_serial_sequence('study_sessions', 'id'), GREATEST((SELECT MAX(id) FROM study_sessions), 1001));

-- ============================================================
-- 4. sentences
-- ============================================================
-- 세션 1001 (3문장, study_count=4 — 1사이클 완료)
INSERT INTO sentences (id, session_id, content, start_sec, end_sec, duration_sec, study_count, created_at)
VALUES
  (2001, 1001, 'Could you please pass me the salt?',                 10.0, 13.5, 3.5, 4, '2026-03-01 09:10:00'),
  (2002, 1001, 'I would really appreciate your help with this.',     14.0, 18.2, 4.2, 4, '2026-03-01 09:10:00'),
  (2003, 1001, 'Let me know if there is anything I can do for you.', 19.0, 24.0, 5.0, 4, '2026-03-01 09:10:00');

-- 세션 1002 (3문장, study_count=4 — 1사이클 완료)
INSERT INTO sentences (id, session_id, content, start_sec, end_sec, duration_sec, study_count, created_at)
VALUES
  (2004, 1002, 'The weather today is absolutely beautiful.',          5.0,  8.8, 3.8, 4, '2026-03-11 09:10:00'),
  (2005, 1002, 'Have you ever thought about traveling abroad?',       9.5, 13.9, 4.4, 4, '2026-03-11 09:10:00'),
  (2006, 1002, 'It has been such a long time since we last met.',    14.5, 19.3, 4.8, 4, '2026-03-11 09:10:00');

-- 세션 1003 (3문장, 일부만 완료)
INSERT INTO sentences (id, session_id, content, start_sec, end_sec, duration_sec, study_count, created_at)
VALUES
  (2007, 1003, 'I am so excited about the new project we are starting.', 20.0, 25.4, 5.4, 4, '2026-03-21 10:10:00'),
  (2008, 1003, 'What do you think about the latest developments?',       26.0, 30.5, 4.5, 2, '2026-03-21 10:10:00'),
  (2009, 1003, 'We should definitely grab lunch together sometime.',     31.0, 35.8, 4.8, 1, '2026-03-21 10:10:00');

SELECT setval(pg_get_serial_sequence('sentences', 'id'), GREATEST((SELECT MAX(id) FROM sentences), 2009));

-- ============================================================
-- 5. evaluations (6개 날짜에 분산)
-- ============================================================

-- ── 2026-03-05: 세션1001 / 문장2001 step1~4 ────────────────
INSERT INTO evaluations (session_id, sentence_id, step, user_transcription, word_level_feedback, boundary_tone_feedback, dynamic_stress_feedback, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  (1001, 2001, 1, 'Could you please pass me the salt',  '[]'::json, '[]'::json, '[]'::json, 72.50, 74.00, 70.00, 71.00, 68.00, 73.00, 75.00, 76.00, '2026-03-05 10:00:00'),
  (1001, 2001, 2, 'Could you please pass me the salt?', '[]'::json, '[]'::json, '[]'::json, 78.00, 80.00, 76.00, 77.00, 74.00, 79.00, 81.00, 82.00, '2026-03-05 10:06:00'),
  (1001, 2001, 3, 'Could you please pass me the salt?', '[]'::json, '[]'::json, '[]'::json, 83.50, 85.00, 82.00, 83.00, 80.00, 84.00, 86.00, 87.00, '2026-03-05 10:12:00'),
  (1001, 2001, 4, 'Could you please pass me the salt?', '[]'::json, '[]'::json, '[]'::json, 88.00, 90.00, 87.00, 88.00, 85.00, 89.00, 91.00, 92.00, '2026-03-05 10:18:00'),
  (1001, 2002, 1, 'I would really appreciate your help', '[]'::json, '[]'::json, '[]'::json, 70.00, 72.00, 68.00, 69.00, 66.00, 71.00, 73.00, 74.00, '2026-03-05 10:30:00'),
  (1001, 2002, 2, 'I would really appreciate your help with this.', '[]'::json, '[]'::json, '[]'::json, 76.50, 78.00, 75.00, 76.00, 73.00, 77.00, 79.00, 80.00, '2026-03-05 10:36:00');

-- ── 2026-03-10: 세션1001 / 문장2002~2003 step3~4 & 리포트 ──
INSERT INTO evaluations (session_id, sentence_id, step, user_transcription, word_level_feedback, boundary_tone_feedback, dynamic_stress_feedback, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  (1001, 2002, 3, 'I would really appreciate your help with this.', '[]'::json, '[]'::json, '[]'::json, 82.00, 84.00, 81.00, 82.00, 79.00, 83.00, 85.00, 86.00, '2026-03-10 09:00:00'),
  (1001, 2002, 4, 'I would really appreciate your help with this.', '[]'::json, '[]'::json, '[]'::json, 87.50, 89.00, 86.00, 87.00, 84.00, 88.00, 90.00, 91.00, '2026-03-10 09:06:00'),
  (1001, 2003, 1, 'Let me know if there is anything I can do', '[]'::json, '[]'::json, '[]'::json, 68.00, 70.00, 66.00, 67.00, 64.00, 69.00, 71.00, 72.00, '2026-03-10 09:20:00'),
  (1001, 2003, 2, 'Let me know if there is anything I can do for you.', '[]'::json, '[]'::json, '[]'::json, 75.00, 77.00, 73.00, 74.00, 71.00, 76.00, 78.00, 79.00, '2026-03-10 09:26:00'),
  (1001, 2003, 3, 'Let me know if there is anything I can do for you.', '[]'::json, '[]'::json, '[]'::json, 81.50, 83.00, 80.00, 81.00, 78.00, 82.00, 84.00, 85.00, '2026-03-10 09:32:00'),
  (1001, 2003, 4, 'Let me know if there is anything I can do for you.', '[]'::json, '[]'::json, '[]'::json, 86.00, 88.00, 85.00, 86.00, 83.00, 87.00, 89.00, 90.00, '2026-03-10 09:38:00');

-- ── 2026-03-15: 세션1002 / 문장2004~2005 step1~4 ───────────
INSERT INTO evaluations (session_id, sentence_id, step, user_transcription, word_level_feedback, boundary_tone_feedback, dynamic_stress_feedback, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  (1002, 2004, 1, 'The weather today is absolutely beautiful',    '[]'::json, '[]'::json, '[]'::json, 74.00, 76.00, 72.00, 73.00, 70.00, 75.00, 77.00, 78.00, '2026-03-15 11:00:00'),
  (1002, 2004, 2, 'The weather today is absolutely beautiful.',   '[]'::json, '[]'::json, '[]'::json, 79.50, 81.00, 78.00, 79.00, 76.00, 80.00, 82.00, 83.00, '2026-03-15 11:06:00'),
  (1002, 2004, 3, 'The weather today is absolutely beautiful.',   '[]'::json, '[]'::json, '[]'::json, 85.00, 87.00, 84.00, 85.00, 82.00, 86.00, 88.00, 89.00, '2026-03-15 11:12:00'),
  (1002, 2004, 4, 'The weather today is absolutely beautiful.',   '[]'::json, '[]'::json, '[]'::json, 90.50, 92.00, 89.00, 90.00, 87.00, 91.00, 93.00, 94.00, '2026-03-15 11:18:00'),
  (1002, 2005, 1, 'Have you ever thought about traveling abroad', '[]'::json, '[]'::json, '[]'::json, 71.00, 73.00, 69.00, 70.00, 67.00, 72.00, 74.00, 75.00, '2026-03-15 11:35:00'),
  (1002, 2005, 2, 'Have you ever thought about traveling abroad?','[]'::json, '[]'::json, '[]'::json, 77.50, 79.00, 76.00, 77.00, 74.00, 78.00, 80.00, 81.00, '2026-03-15 11:41:00');

-- ── 2026-03-20: 세션1002 / 문장2005~2006 step3~4 & 리포트 ──
INSERT INTO evaluations (session_id, sentence_id, step, user_transcription, word_level_feedback, boundary_tone_feedback, dynamic_stress_feedback, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  (1002, 2005, 3, 'Have you ever thought about traveling abroad?', '[]'::json, '[]'::json, '[]'::json, 83.00, 85.00, 82.00, 83.00, 80.00, 84.00, 86.00, 87.00, '2026-03-20 14:00:00'),
  (1002, 2005, 4, 'Have you ever thought about traveling abroad?', '[]'::json, '[]'::json, '[]'::json, 88.50, 90.00, 87.00, 88.00, 85.00, 89.00, 91.00, 92.00, '2026-03-20 14:06:00'),
  (1002, 2006, 1, 'It has been such a long time since we last met',  '[]'::json, '[]'::json, '[]'::json, 69.00, 71.00, 67.00, 68.00, 65.00, 70.00, 72.00, 73.00, '2026-03-20 14:20:00'),
  (1002, 2006, 2, 'It has been such a long time since we last met.', '[]'::json, '[]'::json, '[]'::json, 75.50, 77.00, 74.00, 75.00, 72.00, 76.00, 78.00, 79.00, '2026-03-20 14:26:00'),
  (1002, 2006, 3, 'It has been such a long time since we last met.', '[]'::json, '[]'::json, '[]'::json, 81.00, 83.00, 80.00, 81.00, 78.00, 82.00, 84.00, 85.00, '2026-03-20 14:32:00'),
  (1002, 2006, 4, 'It has been such a long time since we last met.', '[]'::json, '[]'::json, '[]'::json, 86.50, 88.00, 85.00, 86.00, 83.00, 87.00, 89.00, 90.00, '2026-03-20 14:38:00');

-- ── 2026-03-25: 세션1003 / 문장2007 step1~4, 문장2008 step1 ─
INSERT INTO evaluations (session_id, sentence_id, step, user_transcription, word_level_feedback, boundary_tone_feedback, dynamic_stress_feedback, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  (1003, 2007, 1, 'I am so excited about the new project',                  '[]'::json, '[]'::json, '[]'::json, 73.00, 75.00, 71.00, 72.00, 69.00, 74.00, 76.00, 77.00, '2026-03-25 10:00:00'),
  (1003, 2007, 2, 'I am so excited about the new project we are starting.', '[]'::json, '[]'::json, '[]'::json, 79.00, 81.00, 77.00, 78.00, 75.00, 80.00, 82.00, 83.00, '2026-03-25 10:06:00'),
  (1003, 2007, 3, 'I am so excited about the new project we are starting.', '[]'::json, '[]'::json, '[]'::json, 84.50, 86.00, 83.00, 84.00, 81.00, 85.00, 87.00, 88.00, '2026-03-25 10:12:00'),
  (1003, 2007, 4, 'I am so excited about the new project we are starting.', '[]'::json, '[]'::json, '[]'::json, 89.00, 91.00, 88.00, 89.00, 86.00, 90.00, 92.00, 93.00, '2026-03-25 10:18:00'),
  (1003, 2008, 1, 'What do you think about the latest developments',  '[]'::json, '[]'::json, '[]'::json, 70.50, 72.00, 68.00, 69.00, 66.00, 71.00, 73.00, 74.00, '2026-03-25 10:35:00'),
  (1003, 2008, 2, 'What do you think about the latest developments?', '[]'::json, '[]'::json, '[]'::json, 77.00, 79.00, 75.00, 76.00, 73.00, 78.00, 80.00, 81.00, '2026-03-25 10:41:00');

-- ── 2026-03-29: 세션1003 / 문장2008 step3~4, 문장2009 step1 ─
INSERT INTO evaluations (session_id, sentence_id, step, user_transcription, word_level_feedback, boundary_tone_feedback, dynamic_stress_feedback, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  (1003, 2008, 3, 'What do you think about the latest developments?', '[]'::json, '[]'::json, '[]'::json, 82.50, 84.00, 81.00, 82.00, 79.00, 83.00, 85.00, 86.00, '2026-03-29 20:00:00'),
  (1003, 2008, 4, 'What do you think about the latest developments?', '[]'::json, '[]'::json, '[]'::json, 87.00, 89.00, 86.00, 87.00, 84.00, 88.00, 90.00, 91.00, '2026-03-29 20:06:00'),
  (1003, 2009, 1, 'We should definitely grab lunch together sometime.', '[]'::json, '[]'::json, '[]'::json, 68.50, 70.00, 66.00, 67.00, 64.00, 69.00, 71.00, 72.00, '2026-03-29 20:20:00');

SELECT setval(pg_get_serial_sequence('evaluations', 'id'), (SELECT MAX(id) FROM evaluations));

-- ============================================================
-- 6. attendance_logs (user 31 — 8일)
-- ============================================================
INSERT INTO attendance_logs (user_id, visit_date)
VALUES
  (31, '2026-03-03'),
  (31, '2026-03-05'),
  (31, '2026-03-10'),
  (31, '2026-03-12'),
  (31, '2026-03-15'),
  (31, '2026-03-20'),
  (31, '2026-03-25'),
  (31, '2026-03-29')
ON CONFLICT (user_id, visit_date) DO NOTHING;

-- ============================================================
-- 7. reports (완료된 세션 1001, 1002 각 1사이클)
-- ============================================================
INSERT INTO reports (id, session_id, cycle_number, total_score, word_accuracy, prosody_and_stress, word_rhythm_score, boundary_tone_score, dynamic_stress_score, speed_similarity, pause_similarity, created_at)
VALUES
  -- 세션 1001 사이클 1: 문장3개 step4 평균
  (3001, 1001, 1, 87.17, 89.00, 86.00, 87.00, 84.33, 88.00, 90.00, 91.00, '2026-03-10 09:45:00'),
  -- 세션 1002 사이클 1: 문장3개 step4 평균
  (3002, 1002, 1, 88.50, 90.00, 87.00, 88.00, 85.00, 89.00, 91.00, 92.00, '2026-03-20 14:45:00');

SELECT setval(pg_get_serial_sequence('reports', 'id'), GREATEST((SELECT MAX(id) FROM reports), 3002));

-- ============================================================
-- 8. week_sentences (취약 문장 — totalScore < 90)
-- ============================================================
-- 리포트 3001 기준 문장 (모두 90 미만)
INSERT INTO week_sentences (report_id, sentence_id, created_at)
VALUES
  (3001, 2001, '2026-03-10 09:45:00'),
  (3001, 2002, '2026-03-10 09:45:00'),
  (3001, 2003, '2026-03-10 09:45:00'),
  (3002, 2005, '2026-03-20 14:45:00'),
  (3002, 2006, '2026-03-20 14:45:00');

-- ============================================================
-- 9. bookmarks (user 31)
-- ============================================================
INSERT INTO bookmarks (user_id, session_id, created_at)
VALUES
  (31, 1001, '2026-03-10 12:00:00'),
  (31, 1002, '2026-03-20 16:00:00');

-- ============================================================
-- 10. game_sentences (level 1~3, 각 3개)
-- ============================================================
INSERT INTO game_sentences (id, level, content, masked_content, created_at, updated_at)
VALUES
  -- Level 1
  (101, 1, 'The sun rises in the east every morning.',
           'The sun ___ in the east every morning.', NOW(), NOW()),
  (102, 1, 'She drinks a cup of coffee before work.',
           'She ___ a cup of coffee before work.', NOW(), NOW()),
  (103, 1, 'We always eat dinner as a family.',
           'We always ___ dinner as a family.', NOW(), NOW()),
  -- Level 2
  (201, 2, 'The conference will be held in downtown Seoul next week.',
           'The conference will be held in ___ Seoul next week.', NOW(), NOW()),
  (202, 2, 'Scientists have discovered a new species of butterfly in the rainforest.',
           'Scientists have discovered a new ___ of butterfly in the rainforest.', NOW(), NOW()),
  (203, 2, 'The government announced a new policy to reduce carbon emissions.',
           'The government announced a new ___ to reduce carbon emissions.', NOW(), NOW()),
  -- Level 3
  (301, 3, 'The unprecedented economic crisis has prompted world leaders to reconsider their fiscal policies.',
           'The unprecedented economic crisis has prompted world leaders to reconsider their ___ policies.', NOW(), NOW()),
  (302, 3, 'Advances in artificial intelligence are fundamentally transforming the landscape of modern industries.',
           'Advances in artificial intelligence are fundamentally ___ the landscape of modern industries.', NOW(), NOW()),
  (303, 3, 'The archaeological excavation revealed evidence of a previously unknown ancient civilization.',
           'The archaeological excavation revealed evidence of a previously unknown ancient ___.',  NOW(), NOW());

SELECT setval(pg_get_serial_sequence('game_sentences', 'id'), GREATEST((SELECT MAX(id) FROM game_sentences), 303));

-- ============================================================
-- 11. daily_game_sentences (오늘 기준 3일치)
-- ============================================================
INSERT INTO daily_game_sentences (level, game_sentence_id, assigned_date, created_at, updated_at)
VALUES
  (1, 101, CURRENT_DATE - 2, NOW(), NOW()),
  (2, 201, CURRENT_DATE - 2, NOW(), NOW()),
  (3, 301, CURRENT_DATE - 2, NOW(), NOW()),
  (1, 102, CURRENT_DATE - 1, NOW(), NOW()),
  (2, 202, CURRENT_DATE - 1, NOW(), NOW()),
  (3, 302, CURRENT_DATE - 1, NOW(), NOW()),
  (1, 103, CURRENT_DATE,     NOW(), NOW()),
  (2, 203, CURRENT_DATE,     NOW(), NOW()),
  (3, 303, CURRENT_DATE,     NOW(), NOW())
ON CONFLICT (level, assigned_date) DO NOTHING;

-- ============================================================
-- 12. user_game_profiles
-- ============================================================
INSERT INTO user_game_profiles (user_id, tier, weekly_score, consecutive_no_play_weeks, frozen, last_played_week, created_at, updated_at)
VALUES
  (1,  'PLATINUM', 435.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (2,  'PLATINUM', 398.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (3,  'PLATINUM', 372.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (4,  'PLATINUM', 345.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (5,  'PLATINUM', 321.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (6,  'PLATINUM', 298.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (7,  'PLATINUM', 275.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (8,  'PLATINUM', 252.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (9,  'PLATINUM', 231.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (10, 'PLATINUM', 210.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (11, 'GOLD',     468.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (12, 'GOLD',     312.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (13, 'GOLD',     298.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (14, 'GOLD',     225.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (15, 'GOLD',     212.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (16, 'GOLD',     198.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (17, 'GOLD',     185.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (18, 'GOLD',     170.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (19, 'GOLD',     160.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (20, 'GOLD',     152.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (21, 'SILVER',   420.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (22, 'SILVER',   360.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (23, 'SILVER',   300.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (24, 'SILVER',   250.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (25, 'SILVER',   200.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (26, 'SILVER',   160.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (27, 'SILVER',   120.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (28, 'SILVER',    90.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (29, 'SILVER',    60.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  (30, 'SILVER',    30.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW()),
  -- 데모 유저 (GOLD 티어)
  (31, 'GOLD',     310.00, 0, false, date_trunc('week', CURRENT_DATE)::date, NOW(), NOW())
ON CONFLICT (user_id) DO NOTHING;

-- ============================================================
-- 13. game_records
-- ============================================================
INSERT INTO game_records (id, user_id, level, played_date, hearts, avg_total_score, avg_word_rhythm_score, avg_dynamic_stress_score, avg_word_accuracy, final_score, created_at, updated_at)
VALUES
  -- Level 1 (전체 30명)
  (1,  1,  1, CURRENT_DATE, 2, 76.00, 71.50, 69.00, 80.00,  91.20, NOW(), NOW()),
  (2,  2,  1, CURRENT_DATE, 1, 72.50, 68.00, 65.00, 75.50,  79.75, NOW(), NOW()),
  (3,  3,  1, CURRENT_DATE, 3, 85.00, 80.50, 77.00, 89.00, 110.50, NOW(), NOW()),
  (4,  4,  1, CURRENT_DATE, 1, 64.00, 60.00, 57.00, 67.50,  70.40, NOW(), NOW()),
  (5,  5,  1, CURRENT_DATE, 3, 90.00, 85.50, 82.00, 94.00, 117.00, NOW(), NOW()),
  (6,  6,  1, CURRENT_DATE, 2, 68.00, 63.50, 61.00, 71.50,  81.60, NOW(), NOW()),
  (7,  7,  1, CURRENT_DATE, 1, 55.00, 51.50, 49.00, 58.00,  60.50, NOW(), NOW()),
  (8,  8,  1, CURRENT_DATE, 3, 82.00, 77.50, 74.00, 86.00, 106.60, NOW(), NOW()),
  (9,  9,  1, CURRENT_DATE, 2, 74.00, 69.50, 67.00, 77.50,  88.80, NOW(), NOW()),
  (10, 10, 1, CURRENT_DATE, 1, 77.00, 72.50, 69.50, 81.00,  84.70, NOW(), NOW()),
  (11, 11, 1, CURRENT_DATE, 3, 92.00, 87.50, 84.00, 96.00, 119.60, NOW(), NOW()),
  (12, 12, 1, CURRENT_DATE, 2, 80.00, 75.50, 72.00, 84.00,  96.00, NOW(), NOW()),
  (13, 13, 1, CURRENT_DATE, 3, 75.00, 70.50, 68.00, 78.50,  97.50, NOW(), NOW()),
  (14, 14, 1, CURRENT_DATE, 1, 70.00, 65.50, 63.00, 73.50,  77.00, NOW(), NOW()),
  (15, 15, 1, CURRENT_DATE, 2, 66.00, 61.50, 59.00, 69.50,  79.20, NOW(), NOW()),
  (16, 16, 1, CURRENT_DATE, 1, 61.00, 57.00, 54.00, 64.00,  67.10, NOW(), NOW()),
  (17, 17, 1, CURRENT_DATE, 2, 73.00, 68.50, 65.50, 76.50,  87.60, NOW(), NOW()),
  (18, 18, 1, CURRENT_DATE, 0, 58.00, 54.00, 51.50, 61.00,  58.00, NOW(), NOW()),
  (19, 19, 1, CURRENT_DATE, 1, 60.00, 56.00, 53.50, 63.00,  66.00, NOW(), NOW()),
  (20, 20, 1, CURRENT_DATE, 1, 56.00, 52.50, 50.00, 59.00,  61.60, NOW(), NOW()),
  (21, 21, 1, CURRENT_DATE, 3, 88.00, 83.50, 80.00, 92.00, 114.40, NOW(), NOW()),
  (22, 22, 1, CURRENT_DATE, 2, 84.00, 79.50, 76.00, 88.00, 100.80, NOW(), NOW()),
  (23, 23, 1, CURRENT_DATE, 3, 79.00, 74.50, 71.50, 83.00, 102.70, NOW(), NOW()),
  (24, 24, 1, CURRENT_DATE, 2, 71.00, 66.50, 64.00, 74.50,  85.20, NOW(), NOW()),
  (25, 25, 1, CURRENT_DATE, 1, 67.00, 62.50, 60.00, 70.50,  73.70, NOW(), NOW()),
  (26, 26, 1, CURRENT_DATE, 2, 63.00, 58.50, 56.50, 66.00,  75.60, NOW(), NOW()),
  (27, 27, 1, CURRENT_DATE, 1, 57.00, 53.00, 50.50, 60.00,  62.70, NOW(), NOW()),
  (28, 28, 1, CURRENT_DATE, 0, 52.00, 48.50, 46.00, 55.00,  52.00, NOW(), NOW()),
  (29, 29, 1, CURRENT_DATE, 0, 48.00, 44.50, 42.00, 50.50,  48.00, NOW(), NOW()),
  (30, 30, 1, CURRENT_DATE, 0, 44.00, 40.50, 38.50, 46.00,  44.00, NOW(), NOW()),
  -- 데모 유저 level 1, 2
  (31, 31, 1, CURRENT_DATE, 3, 86.00, 81.50, 78.00, 90.00, 111.80, NOW(), NOW()),
  (32, 31, 2, CURRENT_DATE, 2, 82.00, 77.50, 74.50, 86.00, 147.60, NOW(), NOW()),
  -- Level 2 (PLATINUM 1~10 + GOLD 11~17, 19~20)
  (33,  1, 2, CURRENT_DATE, 2, 74.00, 69.50, 67.00, 77.50, 133.20, NOW(), NOW()),
  (34,  2, 2, CURRENT_DATE, 1, 70.00, 65.50, 63.00, 73.50, 115.50, NOW(), NOW()),
  (35,  3, 2, CURRENT_DATE, 3, 83.00, 78.50, 75.00, 87.00, 161.85, NOW(), NOW()),
  (36,  4, 2, CURRENT_DATE, 1, 62.00, 57.50, 55.00, 65.50, 102.30, NOW(), NOW()),
  (37,  5, 2, CURRENT_DATE, 3, 88.00, 83.50, 80.00, 92.00, 171.60, NOW(), NOW()),
  (38,  6, 2, CURRENT_DATE, 2, 66.00, 61.50, 59.00, 69.50, 118.80, NOW(), NOW()),
  (39,  7, 2, CURRENT_DATE, 1, 53.00, 49.00, 47.00, 55.50,  87.45, NOW(), NOW()),
  (40,  8, 2, CURRENT_DATE, 3, 80.00, 75.50, 72.00, 84.00, 156.00, NOW(), NOW()),
  (41,  9, 2, CURRENT_DATE, 2, 72.00, 67.50, 65.00, 75.50, 129.60, NOW(), NOW()),
  (42, 10, 2, CURRENT_DATE, 1, 75.00, 70.50, 67.50, 79.00, 123.75, NOW(), NOW()),
  (43, 11, 2, CURRENT_DATE, 3, 90.00, 85.50, 82.00, 94.00, 175.50, NOW(), NOW()),
  (44, 12, 2, CURRENT_DATE, 2, 78.00, 73.50, 70.50, 82.00, 140.40, NOW(), NOW()),
  (45, 13, 2, CURRENT_DATE, 3, 73.00, 68.50, 66.00, 76.50, 142.35, NOW(), NOW()),
  (46, 14, 2, CURRENT_DATE, 1, 68.00, 63.50, 61.00, 71.50, 112.20, NOW(), NOW()),
  (47, 15, 2, CURRENT_DATE, 2, 64.00, 59.50, 57.00, 67.50, 115.20, NOW(), NOW()),
  (48, 16, 2, CURRENT_DATE, 1, 59.00, 54.50, 52.00, 62.00,  97.35, NOW(), NOW()),
  (49, 17, 2, CURRENT_DATE, 2, 70.00, 65.50, 63.00, 73.50, 126.00, NOW(), NOW()),
  (50, 19, 2, CURRENT_DATE, 1, 58.00, 53.50, 51.00, 61.00,  95.70, NOW(), NOW()),
  (51, 20, 2, CURRENT_DATE, 0, 54.00, 50.00, 47.50, 57.00,  81.00, NOW(), NOW()),
  -- Level 3 (PLATINUM 1~10)
  (52,  1, 3, CURRENT_DATE, 2, 73.00, 68.50, 66.00, 76.50, 175.20, NOW(), NOW()),
  (53,  2, 3, CURRENT_DATE, 1, 68.00, 63.50, 61.00, 71.50, 149.60, NOW(), NOW()),
  (54,  3, 3, CURRENT_DATE, 3, 82.00, 77.50, 74.00, 86.00, 213.20, NOW(), NOW()),
  (55,  4, 3, CURRENT_DATE, 1, 60.00, 55.50, 53.00, 63.00, 132.00, NOW(), NOW()),
  (56,  5, 3, CURRENT_DATE, 3, 86.00, 81.50, 78.00, 90.00, 223.60, NOW(), NOW()),
  (57,  6, 3, CURRENT_DATE, 2, 64.50, 60.00, 57.50, 68.00, 154.80, NOW(), NOW()),
  (58,  7, 3, CURRENT_DATE, 1, 51.50, 47.50, 45.00, 54.00, 113.30, NOW(), NOW()),
  (59,  8, 3, CURRENT_DATE, 2, 79.00, 74.50, 71.50, 83.00, 189.60, NOW(), NOW()),
  (60,  9, 3, CURRENT_DATE, 1, 70.00, 65.50, 63.00, 73.50, 154.00, NOW(), NOW()),
  (61, 10, 3, CURRENT_DATE, 2, 73.50, 69.00, 66.50, 77.00, 176.40, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

SELECT setval(pg_get_serial_sequence('game_records', 'id'), GREATEST((SELECT MAX(id) FROM game_records), 61));

-- ============================================================
-- 14. daily_best_records
-- ============================================================
INSERT INTO daily_best_records (user_id, level, record_date, game_record_id, best_final_score)
VALUES
  -- Level 1 (전체 31명)
  (1,  1, CURRENT_DATE,  1,  91.20),
  (2,  1, CURRENT_DATE,  2,  79.75),
  (3,  1, CURRENT_DATE,  3, 110.50),
  (4,  1, CURRENT_DATE,  4,  70.40),
  (5,  1, CURRENT_DATE,  5, 117.00),
  (6,  1, CURRENT_DATE,  6,  81.60),
  (7,  1, CURRENT_DATE,  7,  60.50),
  (8,  1, CURRENT_DATE,  8, 106.60),
  (9,  1, CURRENT_DATE,  9,  88.80),
  (10, 1, CURRENT_DATE, 10,  84.70),
  (11, 1, CURRENT_DATE, 11, 119.60),
  (12, 1, CURRENT_DATE, 12,  96.00),
  (13, 1, CURRENT_DATE, 13,  97.50),
  (14, 1, CURRENT_DATE, 14,  77.00),
  (15, 1, CURRENT_DATE, 15,  79.20),
  (16, 1, CURRENT_DATE, 16,  67.10),
  (17, 1, CURRENT_DATE, 17,  87.60),
  (18, 1, CURRENT_DATE, 18,  58.00),
  (19, 1, CURRENT_DATE, 19,  66.00),
  (20, 1, CURRENT_DATE, 20,  61.60),
  (21, 1, CURRENT_DATE, 21, 114.40),
  (22, 1, CURRENT_DATE, 22, 100.80),
  (23, 1, CURRENT_DATE, 23, 102.70),
  (24, 1, CURRENT_DATE, 24,  85.20),
  (25, 1, CURRENT_DATE, 25,  73.70),
  (26, 1, CURRENT_DATE, 26,  75.60),
  (27, 1, CURRENT_DATE, 27,  62.70),
  (28, 1, CURRENT_DATE, 28,  52.00),
  (29, 1, CURRENT_DATE, 29,  48.00),
  (30, 1, CURRENT_DATE, 30,  44.00),
  (31, 1, CURRENT_DATE, 31, 111.80),
  -- Level 2 (PLATINUM 1~10, GOLD 11~17, 19~20, 데모31)
  (1,  2, CURRENT_DATE, 33, 133.20),
  (2,  2, CURRENT_DATE, 34, 115.50),
  (3,  2, CURRENT_DATE, 35, 161.85),
  (4,  2, CURRENT_DATE, 36, 102.30),
  (5,  2, CURRENT_DATE, 37, 171.60),
  (6,  2, CURRENT_DATE, 38, 118.80),
  (7,  2, CURRENT_DATE, 39,  87.45),
  (8,  2, CURRENT_DATE, 40, 156.00),
  (9,  2, CURRENT_DATE, 41, 129.60),
  (10, 2, CURRENT_DATE, 42, 123.75),
  (11, 2, CURRENT_DATE, 43, 175.50),
  (12, 2, CURRENT_DATE, 44, 140.40),
  (13, 2, CURRENT_DATE, 45, 142.35),
  (14, 2, CURRENT_DATE, 46, 112.20),
  (15, 2, CURRENT_DATE, 47, 115.20),
  (16, 2, CURRENT_DATE, 48,  97.35),
  (17, 2, CURRENT_DATE, 49, 126.00),
  (19, 2, CURRENT_DATE, 50,  95.70),
  (20, 2, CURRENT_DATE, 51,  81.00),
  (31, 2, CURRENT_DATE, 32, 147.60),
  -- Level 3 (PLATINUM 1~10)
  (1,  3, CURRENT_DATE, 52, 175.20),
  (2,  3, CURRENT_DATE, 53, 149.60),
  (3,  3, CURRENT_DATE, 54, 213.20),
  (4,  3, CURRENT_DATE, 55, 132.00),
  (5,  3, CURRENT_DATE, 56, 223.60),
  (6,  3, CURRENT_DATE, 57, 154.80),
  (7,  3, CURRENT_DATE, 58, 113.30),
  (8,  3, CURRENT_DATE, 59, 189.60),
  (9,  3, CURRENT_DATE, 60, 154.00),
  (10, 3, CURRENT_DATE, 61, 176.40)
ON CONFLICT (user_id, level, record_date) DO NOTHING;

-- ============================================================
