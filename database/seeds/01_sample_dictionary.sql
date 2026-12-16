INSERT INTO dictionary_entries
(headword_kanji, reading_kana, romaji, part_of_speech, jlpt_level, english_meanings, burmese_meanings, is_verified_source)
VALUES
('駅', 'えき', 'eki', 'Noun', 'N5', ARRAY['train station', 'station'], ARRAY['ရထားဘူတာ'], TRUE),
('病院', 'びょういん', 'byouin', 'Noun', 'N5', ARRAY['hospital'], ARRAY['ဆေးရုံ'], TRUE),
('スーパー', 'すーぱー', 'suupaa', 'Noun', 'N5', ARRAY['supermarket'], ARRAY['စူပါမားကတ်'], TRUE);

INSERT INTO kanji_entries
(character_glyph, stroke_count, onyomi, kunyomi, english_meanings, burmese_meanings, jlpt_level)
VALUES
('駅', 14, ARRAY['エキ'], ARRAY[]::TEXT[], ARRAY['station'], ARRAY['ဘူတာ'], 'N5'),
('病', 10, ARRAY['ビョウ', 'ヘイ'], ARRAY['やまい', 'やむ'], ARRAY['ill', 'sick'], ARRAY['နာမကျန်း'], 'N5');
