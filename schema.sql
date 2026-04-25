-- LinguaFlow Database Schema
-- Run this file first: mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS linguaflow CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE linguaflow;

-- ─────────────────────────────────────────────
-- USERS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    password VARCHAR(256) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────
-- LANGUAGES
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS languages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(10) NOT NULL,
    name VARCHAR(60) NOT NULL,
    flag VARCHAR(10) NOT NULL,
    speech_code VARCHAR(20) NOT NULL   -- BCP-47 code for Web Speech API
);

INSERT IGNORE INTO languages (id, code, name, flag, speech_code) VALUES
(1,  'es', 'Spanish',    'es', 'es-ES'),
(2,  'fr', 'French',     'fr', 'fr-FR'),
(3,  'de', 'German',     'de', 'de-DE'),
(4,  'ja', 'Japanese',   'jp', 'ja-JP'),
(5,  'zh', 'Mandarin',   'cn', 'zh-CN'),
(6,  'it', 'Italian',    'it', 'it-IT'),
(7,  'pt', 'Portuguese', 'br', 'pt-BR'),
(8,  'ar', 'Arabic',     'sa', 'ar-SA'),
(9,  'hi', 'Hindi',      'in', 'hi-IN'),
(10, 'ko', 'Korean',     'kr', 'ko-KR');

-- ─────────────────────────────────────────────
-- VOCABULARY
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS vocabulary (
    id INT AUTO_INCREMENT PRIMARY KEY,
    language_id INT NOT NULL,
    english VARCHAR(200) NOT NULL,
    translation VARCHAR(200) NOT NULL,
    pronunciation VARCHAR(200),
    category VARCHAR(60) NOT NULL DEFAULT 'General',
    difficulty ENUM('beginner','intermediate','advanced') DEFAULT 'beginner',
    FOREIGN KEY (language_id) REFERENCES languages(id)
);

-- Spanish
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(1,'Hello','Hola','OH-lah','Greetings','beginner'),
(1,'Good morning','Buenos días','BWEH-nos DEE-as','Greetings','beginner'),
(1,'Thank you','Gracias','GRAH-syahs','Greetings','beginner'),
(1,'Please','Por favor','por fah-VOR','Greetings','beginner'),
(1,'Where is the bathroom?','¿Dónde está el baño?','DON-deh es-TAH el BAH-nyoh','Travel','intermediate'),
(1,'I don\'t understand','No entiendo','no en-TYEN-doh','Phrases','beginner'),
(1,'Apple','Manzana','man-SAH-nah','Food','beginner'),
(1,'Water','Agua','AH-gwah','Food','beginner'),
(1,'I love you','Te quiero','teh KYEH-roh','Emotions','intermediate'),
(1,'How much does it cost?','¿Cuánto cuesta?','KWAHN-toh KWES-tah','Shopping','intermediate');

-- French
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(2,'Hello','Bonjour','bohn-ZHOOR','Greetings','beginner'),
(2,'Good evening','Bonsoir','bohn-SWAHR','Greetings','beginner'),
(2,'Thank you','Merci','mehr-SEE','Greetings','beginner'),
(2,'Please','S\'il vous plaît','seel voo PLEH','Greetings','beginner'),
(2,'Where is the station?','Où est la gare?','oo eh lah GAHR','Travel','intermediate'),
(2,'I don\'t understand','Je ne comprends pas','zhuh nuh kohm-PRAHN pah','Phrases','beginner'),
(2,'Bread','Pain','pan','Food','beginner'),
(2,'Water','Eau','oh','Food','beginner'),
(2,'I love you','Je t\'aime','zhuh TEM','Emotions','intermediate'),
(2,'How much is it?','C\'est combien?','seh kohm-BYAN','Shopping','intermediate');

-- German
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(3,'Hello','Hallo','HAH-loh','Greetings','beginner'),
(3,'Good morning','Guten Morgen','GOO-ten MOR-gen','Greetings','beginner'),
(3,'Thank you','Danke','DAHN-keh','Greetings','beginner'),
(3,'Please','Bitte','BIT-teh','Greetings','beginner'),
(3,'Where is the train?','Wo ist der Zug?','vo ist dair TSOOK','Travel','intermediate'),
(3,'I don\'t understand','Ich verstehe nicht','ikh fer-SHTAY-uh nikht','Phrases','beginner'),
(3,'Apple','Apfel','AHP-fel','Food','beginner'),
(3,'Water','Wasser','VAH-ser','Food','beginner'),
(3,'I love you','Ich liebe dich','ikh LEE-buh dikh','Emotions','intermediate'),
(3,'How much does it cost?','Wie viel kostet das?','vee feel KOS-tet dahs','Shopping','intermediate');

-- Japanese
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(4,'Hello','こんにちは','kon-ni-chi-WA','Greetings','beginner'),
(4,'Good morning','おはようございます','o-ha-YO go-zai-mas','Greetings','beginner'),
(4,'Thank you','ありがとうございます','a-ri-GA-to go-zai-mas','Greetings','beginner'),
(4,'Please','お願いします','o-ne-GAI shi-mas','Greetings','beginner'),
(4,'Where is the station?','駅はどこですか？','e-KI wa DO-ko des-ka','Travel','intermediate'),
(4,'I don\'t understand','わかりません','wa-ka-ri-MAS-en','Phrases','beginner'),
(4,'Rice','ご飯','go-HAN','Food','beginner'),
(4,'Water','水','MI-zu','Food','beginner'),
(4,'I love you','愛しています','ai-shi-TE i-mas','Emotions','intermediate'),
(4,'How much is it?','いくらですか？','i-KU-ra des-ka','Shopping','intermediate');

-- Mandarin
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(5,'Hello','你好','nǐ hǎo','Greetings','beginner'),
(5,'Good morning','早上好','zǎo shàng hǎo','Greetings','beginner'),
(5,'Thank you','谢谢','xiè xiè','Greetings','beginner'),
(5,'Please','请','qǐng','Greetings','beginner'),
(5,'Where is the bathroom?','洗手间在哪里？','xǐ shǒu jiān zài nǎ lǐ','Travel','intermediate'),
(5,'I don\'t understand','我不明白','wǒ bù míng bái','Phrases','beginner'),
(5,'Rice','米饭','mǐ fàn','Food','beginner'),
(5,'Water','水','shuǐ','Food','beginner'),
(5,'I love you','我爱你','wǒ ài nǐ','Emotions','intermediate'),
(5,'How much is it?','多少钱？','duō shǎo qián','Shopping','intermediate');

-- Italian
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(6,'Hello','Ciao','CHOW','Greetings','beginner'),
(6,'Good morning','Buongiorno','bwon-JOR-no','Greetings','beginner'),
(6,'Thank you','Grazie','GRAH-tsyeh','Greetings','beginner'),
(6,'Please','Per favore','pehr fah-VOH-reh','Greetings','beginner'),
(6,'Where is the hotel?','Dov\'è l\'hotel?','doh-VEH lo-TEL','Travel','intermediate'),
(6,'I don\'t understand','Non capisco','non kah-PIS-koh','Phrases','beginner'),
(6,'Pizza','Pizza','PEET-tsah','Food','beginner'),
(6,'Water','Acqua','AHK-kwah','Food','beginner'),
(6,'I love you','Ti amo','tee AH-mo','Emotions','intermediate'),
(6,'How much is it?','Quanto costa?','KWAHN-toh KOS-tah','Shopping','intermediate');

-- Portuguese
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(7,'Hello','Olá','oh-LAH','Greetings','beginner'),
(7,'Good morning','Bom dia','bohn JEE-ah','Greetings','beginner'),
(7,'Thank you','Obrigado','oh-bree-GAH-doo','Greetings','beginner'),
(7,'Please','Por favor','por fah-VOR','Greetings','beginner'),
(7,'Where is the beach?','Onde fica a praia?','ON-ji FEE-kah ah PRAI-ah','Travel','intermediate'),
(7,'I don\'t understand','Não entendo','now en-TEN-doo','Phrases','beginner'),
(7,'Bread','Pão','pow','Food','beginner'),
(7,'Water','Água','AH-gwah','Food','beginner'),
(7,'I love you','Eu te amo','ew teh AH-moo','Emotions','intermediate'),
(7,'How much is it?','Quanto custa?','KWAHN-too KUS-tah','Shopping','intermediate');

-- Arabic
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(8,'Hello','مرحبا','mar-HA-ban','Greetings','beginner'),
(8,'Good morning','صباح الخير','sa-BAH al-KHAYR','Greetings','beginner'),
(8,'Thank you','شكرا','SHUK-ran','Greetings','beginner'),
(8,'Please','من فضلك','min FAD-lak','Greetings','beginner'),
(8,'Where is the mosque?','أين المسجد؟','AY-na al-MAS-jid','Travel','intermediate'),
(8,'I don\'t understand','لا أفهم','la AF-ham','Phrases','beginner'),
(8,'Bread','خبز','KHUBZ','Food','beginner'),
(8,'Water','ماء','MAH','Food','beginner'),
(8,'I love you','أحبك','u-HEB-bak','Emotions','intermediate'),
(8,'How much is it?','بكم هذا؟','bi-KAM HA-za','Shopping','intermediate');

-- Hindi
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(9,'Hello','नमस्ते','na-MAS-teh','Greetings','beginner'),
(9,'Good morning','सुप्रभात','su-pra-BHAT','Greetings','beginner'),
(9,'Thank you','धन्यवाद','dhan-ya-VAD','Greetings','beginner'),
(9,'Please','कृपया','KRIP-ya','Greetings','beginner'),
(9,'Where is the hospital?','अस्पताल कहाँ है?','as-pa-TAL ka-HAN hai','Travel','intermediate'),
(9,'I don\'t understand','मुझे समझ नहीं आया','mu-JHE sa-MAJH na-HIN aa-ya','Phrases','beginner'),
(9,'Rice','चावल','CHA-val','Food','beginner'),
(9,'Water','पानी','PAA-ni','Food','beginner'),
(9,'I love you','मैं तुमसे प्यार करता हूँ','main tum-SE pyar kar-TA hun','Emotions','intermediate'),
(9,'How much is it?','यह कितने का है?','yeh KIT-ne ka hai','Shopping','intermediate');

-- Korean
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(10,'Hello','안녕하세요','an-NYONG-ha-se-yo','Greetings','beginner'),
(10,'Good morning','좋은 아침이에요','jo-EUN a-CHIM-i-e-yo','Greetings','beginner'),
(10,'Thank you','감사합니다','kam-SA-ham-ni-da','Greetings','beginner'),
(10,'Please','제발','JE-bal','Greetings','beginner'),
(10,'Where is the subway?','지하철이 어디예요?','ji-HA-chol-i o-DI-ye-yo','Travel','intermediate'),
(10,'I don\'t understand','이해가 안 돼요','i-HE-ga an DWE-yo','Phrases','beginner'),
(10,'Rice','밥','bap','Food','beginner'),
(10,'Water','물','mul','Food','beginner'),
(10,'I love you','사랑해요','sa-RANG-he-yo','Emotions','intermediate'),
(10,'How much is it?','얼마예요?','ol-MA-ye-yo','Shopping','intermediate');

-- ─────────────────────────────────────────────
-- SPEECH PRACTICE SENTENCES
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS speech_sentences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    language_id INT NOT NULL,
    sentence TEXT NOT NULL,
    english_meaning TEXT NOT NULL,
    difficulty ENUM('beginner','intermediate','advanced') DEFAULT 'beginner',
    category VARCHAR(60) DEFAULT 'General',
    FOREIGN KEY (language_id) REFERENCES languages(id)
);

INSERT IGNORE INTO speech_sentences (language_id, sentence, english_meaning, difficulty, category) VALUES
-- Spanish
(1,'Hola, ¿cómo estás?','Hello, how are you?','beginner','Greetings'),
(1,'Me llamo Juan.','My name is Juan.','beginner','Introductions'),
(1,'¿Dónde está el restaurante?','Where is the restaurant?','intermediate','Travel'),
(1,'Quisiera una mesa para dos personas.','I would like a table for two.','intermediate','Dining'),
(1,'El cielo está despejado hoy.','The sky is clear today.','advanced','Weather'),
-- French
(2,'Bonjour, comment allez-vous?','Hello, how are you?','beginner','Greetings'),
(2,'Je m\'appelle Marie.','My name is Marie.','beginner','Introductions'),
(2,'Où est la boulangerie?','Where is the bakery?','intermediate','Travel'),
(2,'Je voudrais un café, s\'il vous plaît.','I would like a coffee, please.','intermediate','Dining'),
(2,'Il fait beau aujourd\'hui.','The weather is nice today.','advanced','Weather'),
-- German
(3,'Guten Tag, wie geht es Ihnen?','Good day, how are you?','beginner','Greetings'),
(3,'Ich heiße Thomas.','My name is Thomas.','beginner','Introductions'),
(3,'Wo ist der Bahnhof?','Where is the train station?','intermediate','Travel'),
(3,'Ich möchte bitte die Karte.','I would like the menu, please.','intermediate','Dining'),
(3,'Das Wetter ist heute schön.','The weather is nice today.','advanced','Weather'),
-- Japanese
(4,'はじめまして。','Nice to meet you.','beginner','Greetings'),
(4,'私の名前は田中です。','My name is Tanaka.','beginner','Introductions'),
(4,'駅はどこですか？','Where is the station?','intermediate','Travel'),
(4,'メニューをください。','Please give me the menu.','intermediate','Dining'),
(4,'今日はいい天気ですね。','The weather is nice today, isn\'t it?','advanced','Weather'),
-- Mandarin
(5,'你好，你好吗？','Hello, how are you?','beginner','Greetings'),
(5,'我叫李明。','My name is Li Ming.','beginner','Introductions'),
(5,'火车站在哪里？','Where is the train station?','intermediate','Travel'),
(5,'请给我菜单。','Please give me the menu.','intermediate','Dining'),
(5,'今天天气很好。','The weather is nice today.','advanced','Weather'),
-- Italian
(6,'Ciao, come stai?','Hello, how are you?','beginner','Greetings'),
(6,'Mi chiamo Marco.','My name is Marco.','beginner','Introductions'),
(6,'Dov\'è la stazione?','Where is the station?','intermediate','Travel'),
(6,'Vorrei un tavolo per due.','I would like a table for two.','intermediate','Dining'),
(6,'Oggi il tempo è bello.','The weather is nice today.','advanced','Weather'),
-- Portuguese
(7,'Olá, como vai você?','Hello, how are you?','beginner','Greetings'),
(7,'Meu nome é Carlos.','My name is Carlos.','beginner','Introductions'),
(7,'Onde fica a estação?','Where is the station?','intermediate','Travel'),
(7,'Gostaria de uma mesa para dois.','I would like a table for two.','intermediate','Dining'),
(7,'O tempo está bom hoje.','The weather is nice today.','advanced','Weather'),
-- Arabic
(8,'مرحبا، كيف حالك؟','Hello, how are you?','beginner','Greetings'),
(8,'اسمي أحمد.','My name is Ahmed.','beginner','Introductions'),
(8,'أين المحطة؟','Where is the station?','intermediate','Travel'),
(8,'أريد طاولة لشخصين.','I would like a table for two.','intermediate','Dining'),
(8,'الطقس جميل اليوم.','The weather is nice today.','advanced','Weather'),
-- Hindi
(9,'नमस्ते, आप कैसे हैं?','Hello, how are you?','beginner','Greetings'),
(9,'मेरा नाम राज है।','My name is Raj.','beginner','Introductions'),
(9,'स्टेशन कहाँ है?','Where is the station?','intermediate','Travel'),
(9,'मुझे दो लोगों के लिए टेबल चाहिए।','I would like a table for two.','intermediate','Dining'),
(9,'आज मौसम अच्छा है।','The weather is nice today.','advanced','Weather'),
-- Korean
(10,'안녕하세요, 어떻게 지내세요?','Hello, how are you?','beginner','Greetings'),
(10,'제 이름은 김지수입니다.','My name is Kim Jisu.','beginner','Introductions'),
(10,'역이 어디예요?','Where is the station?','intermediate','Travel'),
(10,'두 명 자리 주세요.','A table for two, please.','intermediate','Dining'),
(10,'오늘 날씨가 좋네요.','The weather is nice today.','advanced','Weather');

-- ─────────────────────────────────────────────
-- PROGRESS TRACKING
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS progress (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    language_id INT NOT NULL,
    words_learned INT DEFAULT 0,
    quiz_score_avg FLOAT DEFAULT 0,
    speech_attempts INT DEFAULT 0,
    streak_days INT DEFAULT 0,
    last_active DATE,
    UNIQUE KEY uq_user_lang (user_id, language_id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (language_id) REFERENCES languages(id)
);

-- ─────────────────────────────────────────────
-- QUIZ RESULTS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS quiz_results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    language_id INT NOT NULL,
    score INT NOT NULL,
    total INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (language_id) REFERENCES languages(id)
);

-- ─────────────────────────────────────────────
-- SPEECH RESULTS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS speech_results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    language_id INT NOT NULL,
    sentence_id INT NOT NULL,
    spoken_text TEXT,
    score FLOAT DEFAULT 0,
    feedback JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (language_id) REFERENCES languages(id),
    FOREIGN KEY (sentence_id) REFERENCES speech_sentences(id)
);

-- ─────────────────────────────────────────────
-- FLASHCARD SESSIONS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS flashcard_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    language_id INT NOT NULL,
    cards_reviewed INT DEFAULT 0,
    cards_correct INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (language_id) REFERENCES languages(id)
);

-- ─────────────────────────────────────────────────────────────────────────────
-- EXTENDED VOCABULARY (30 more words per language)
-- ─────────────────────────────────────────────────────────────────────────────

-- SPANISH extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(1,'Good night','Buenas noches','BWEH-nas NOH-ches','Greetings','beginner'),
(1,'Goodbye','Adiós','ah-DYOS','Greetings','beginner'),
(1,'Yes','Sí','see','Basics','beginner'),
(1,'No','No','noh','Basics','beginner'),
(1,'I am sorry','Lo siento','loh SYEN-toh','Phrases','beginner'),
(1,'Excuse me','Perdón','pehr-DON','Phrases','beginner'),
(1,'Help','Ayuda','ah-YOO-dah','Emergency','beginner'),
(1,'Doctor','Médico','MEH-dee-koh','Health','intermediate'),
(1,'Hospital','Hospital','os-pee-TAL','Health','intermediate'),
(1,'Monday','Lunes','LOO-nes','Days','beginner'),
(1,'Tuesday','Martes','MAR-tes','Days','beginner'),
(1,'Wednesday','Miércoles','MYEHR-koh-les','Days','beginner'),
(1,'Thursday','Jueves','HWEH-ves','Days','beginner'),
(1,'Friday','Viernes','VYEHR-nes','Days','beginner'),
(1,'Saturday','Sábado','SAH-bah-doh','Days','beginner'),
(1,'Sunday','Domingo','doh-MING-go','Days','beginner'),
(1,'One','Uno','OO-noh','Numbers','beginner'),
(1,'Two','Dos','dohs','Numbers','beginner'),
(1,'Three','Tres','trehs','Numbers','beginner'),
(1,'Four','Cuatro','KWAH-troh','Numbers','beginner'),
(1,'Five','Cinco','SING-koh','Numbers','beginner'),
(1,'House','Casa','KAH-sah','Home','beginner'),
(1,'Family','Familia','fah-MEE-lyah','Family','beginner'),
(1,'Mother','Madre','MAH-dreh','Family','beginner'),
(1,'Father','Padre','PAH-dreh','Family','beginner'),
(1,'Brother','Hermano','ehr-MAH-noh','Family','beginner'),
(1,'Sister','Hermana','ehr-MAH-nah','Family','beginner'),
(1,'Friend','Amigo','ah-MEE-goh','Social','beginner'),
(1,'Book','Libro','LEE-broh','School','beginner'),
(1,'School','Escuela','es-KWEH-lah','School','beginner');

-- FRENCH extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(2,'Good night','Bonne nuit','bon NWEE','Greetings','beginner'),
(2,'Goodbye','Au revoir','oh ruh-VWAR','Greetings','beginner'),
(2,'Yes','Oui','wee','Basics','beginner'),
(2,'No','Non','nohn','Basics','beginner'),
(2,'I am sorry','Je suis désolé','zhuh swee day-zoh-LAY','Phrases','beginner'),
(2,'Excuse me','Excusez-moi','ex-koo-zay MWAH','Phrases','beginner'),
(2,'Help','Aide','ed','Emergency','beginner'),
(2,'Doctor','Médecin','mayd-SAN','Health','intermediate'),
(2,'Hospital','Hôpital','oh-pee-TAL','Health','intermediate'),
(2,'Monday','Lundi','LUN-dee','Days','beginner'),
(2,'Tuesday','Mardi','mar-DEE','Days','beginner'),
(2,'Wednesday','Mercredi','mehr-kruh-DEE','Days','beginner'),
(2,'Thursday','Jeudi','zhuh-DEE','Days','beginner'),
(2,'Friday','Vendredi','vahn-druh-DEE','Days','beginner'),
(2,'Saturday','Samedi','sahm-DEE','Days','beginner'),
(2,'Sunday','Dimanche','dee-MAHNSH','Days','beginner'),
(2,'One','Un','uhn','Numbers','beginner'),
(2,'Two','Deux','duh','Numbers','beginner'),
(2,'Three','Trois','twah','Numbers','beginner'),
(2,'House','Maison','meh-ZOHN','Home','beginner'),
(2,'Family','Famille','fah-MEE','Family','beginner'),
(2,'Mother','Mère','mehr','Family','beginner'),
(2,'Father','Père','pehr','Family','beginner'),
(2,'Brother','Frère','frehr','Family','beginner'),
(2,'Sister','Sœur','suhr','Family','beginner'),
(2,'Friend','Ami','ah-MEE','Social','beginner'),
(2,'Book','Livre','lee-vruh','School','beginner'),
(2,'School','École','ay-KOL','School','beginner'),
(2,'Car','Voiture','vwah-TYOOR','Transport','beginner'),
(2,'Train','Train','tran','Transport','beginner');

-- GERMAN extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(3,'Good night','Gute Nacht','GOO-teh nakht','Greetings','beginner'),
(3,'Goodbye','Auf Wiedersehen','owf VEE-der-zayn','Greetings','beginner'),
(3,'Yes','Ja','yah','Basics','beginner'),
(3,'No','Nein','nyn','Basics','beginner'),
(3,'I am sorry','Es tut mir leid','es toot meer lyt','Phrases','beginner'),
(3,'Excuse me','Entschuldigung','ent-SHUL-di-goong','Phrases','beginner'),
(3,'Help','Hilfe','HIL-feh','Emergency','beginner'),
(3,'Doctor','Arzt','artst','Health','intermediate'),
(3,'Hospital','Krankenhaus','KRAN-ken-hows','Health','intermediate'),
(3,'Monday','Montag','MON-tahk','Days','beginner'),
(3,'Tuesday','Dienstag','DEENS-tahk','Days','beginner'),
(3,'Wednesday','Mittwoch','MIT-vokh','Days','beginner'),
(3,'Thursday','Donnerstag','DON-ers-tahk','Days','beginner'),
(3,'Friday','Freitag','FRY-tahk','Days','beginner'),
(3,'Saturday','Samstag','ZAHMS-tahk','Days','beginner'),
(3,'Sunday','Sonntag','ZON-tahk','Days','beginner'),
(3,'One','Eins','yns','Numbers','beginner'),
(3,'Two','Zwei','tsvy','Numbers','beginner'),
(3,'Three','Drei','dry','Numbers','beginner'),
(3,'House','Haus','hows','Home','beginner'),
(3,'Family','Familie','fah-MEE-lyeh','Family','beginner'),
(3,'Mother','Mutter','MOO-ter','Family','beginner'),
(3,'Father','Vater','FAH-ter','Family','beginner'),
(3,'Brother','Bruder','BROO-der','Family','beginner'),
(3,'Sister','Schwester','SHVES-ter','Family','beginner'),
(3,'Friend','Freund','froynt','Social','beginner'),
(3,'Book','Buch','bookh','School','beginner'),
(3,'School','Schule','SHOO-leh','School','beginner'),
(3,'Car','Auto','OW-toh','Transport','beginner'),
(3,'Train','Zug','tsook','Transport','beginner');

-- JAPANESE extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(4,'Good night','おやすみなさい','o-ya-su-mi-na-SAI','Greetings','beginner'),
(4,'Goodbye','さようなら','sa-yo-u-NA-ra','Greetings','beginner'),
(4,'Yes','はい','HAI','Basics','beginner'),
(4,'No','いいえ','i-I-e','Basics','beginner'),
(4,'I am sorry','すみません','su-mi-MA-sen','Phrases','beginner'),
(4,'Excuse me','失礼します','shitsu-REI shi-mas','Phrases','intermediate'),
(4,'Help','助けて','ta-su-KE-te','Emergency','beginner'),
(4,'Doctor','医者','i-SHA','Health','intermediate'),
(4,'Hospital','病院','BYO-in','Health','intermediate'),
(4,'Monday','月曜日','ge-TSU-yo-bi','Days','beginner'),
(4,'Tuesday','火曜日','ka-YO-bi','Days','beginner'),
(4,'Wednesday','水曜日','SUI-yo-bi','Days','beginner'),
(4,'Thursday','木曜日','MO-ku-yo-bi','Days','beginner'),
(4,'Friday','金曜日','KIN-yo-bi','Days','beginner'),
(4,'Saturday','土曜日','DO-yo-bi','Days','beginner'),
(4,'Sunday','日曜日','ni-CHI-yo-bi','Days','beginner'),
(4,'One','一','i-CHI','Numbers','beginner'),
(4,'Two','二','NI','Numbers','beginner'),
(4,'Three','三','SAN','Numbers','beginner'),
(4,'House','家','IE','Home','beginner'),
(4,'Family','家族','ka-ZO-ku','Family','beginner'),
(4,'Mother','お母さん','o-KA-san','Family','beginner'),
(4,'Father','お父さん','o-TO-san','Family','beginner'),
(4,'Brother','兄弟','KYO-dai','Family','beginner'),
(4,'Sister','姉妹','SHI-mai','Family','beginner'),
(4,'Friend','友達','to-MO-da-chi','Social','beginner'),
(4,'Book','本','HON','School','beginner'),
(4,'School','学校','GA-kko','School','beginner'),
(4,'Car','車','ku-RU-ma','Transport','beginner'),
(4,'Train','電車','DEN-sha','Transport','beginner');

-- MANDARIN extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(5,'Good night','晚安','wǎn ān','Greetings','beginner'),
(5,'Goodbye','再见','zài jiàn','Greetings','beginner'),
(5,'Yes','是','shì','Basics','beginner'),
(5,'No','不','bù','Basics','beginner'),
(5,'I am sorry','对不起','duì bu qǐ','Phrases','beginner'),
(5,'Excuse me','请问','qǐng wèn','Phrases','beginner'),
(5,'Help','帮助','bāng zhù','Emergency','beginner'),
(5,'Doctor','医生','yī shēng','Health','intermediate'),
(5,'Hospital','医院','yī yuàn','Health','intermediate'),
(5,'Monday','星期一','xīng qī yī','Days','beginner'),
(5,'Tuesday','星期二','xīng qī èr','Days','beginner'),
(5,'Wednesday','星期三','xīng qī sān','Days','beginner'),
(5,'Thursday','星期四','xīng qī sì','Days','beginner'),
(5,'Friday','星期五','xīng qī wǔ','Days','beginner'),
(5,'Saturday','星期六','xīng qī liù','Days','beginner'),
(5,'Sunday','星期天','xīng qī tiān','Days','beginner'),
(5,'One','一','yī','Numbers','beginner'),
(5,'Two','二','èr','Numbers','beginner'),
(5,'Three','三','sān','Numbers','beginner'),
(5,'House','房子','fáng zi','Home','beginner'),
(5,'Family','家庭','jiā tíng','Family','beginner'),
(5,'Mother','妈妈','mā ma','Family','beginner'),
(5,'Father','爸爸','bà ba','Family','beginner'),
(5,'Brother','兄弟','xiōng dì','Family','beginner'),
(5,'Sister','姐妹','jiě mèi','Family','beginner'),
(5,'Friend','朋友','péng yǒu','Social','beginner'),
(5,'Book','书','shū','School','beginner'),
(5,'School','学校','xué xiào','School','beginner'),
(5,'Car','汽车','qì chē','Transport','beginner'),
(5,'Train','火车','huǒ chē','Transport','beginner');

-- ITALIAN extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(6,'Good night','Buonanotte','bwoh-nah-NOT-teh','Greetings','beginner'),
(6,'Goodbye','Arrivederci','ar-ree-veh-DEHR-chee','Greetings','beginner'),
(6,'Yes','Sì','see','Basics','beginner'),
(6,'No','No','noh','Basics','beginner'),
(6,'I am sorry','Mi dispiace','mee dees-PYAH-cheh','Phrases','beginner'),
(6,'Excuse me','Scusi','SKOO-zee','Phrases','beginner'),
(6,'Help','Aiuto','ah-YOO-toh','Emergency','beginner'),
(6,'Doctor','Medico','MEH-dee-koh','Health','intermediate'),
(6,'Hospital','Ospedale','os-peh-DAH-leh','Health','intermediate'),
(6,'Monday','Lunedì','loo-neh-DEE','Days','beginner'),
(6,'Tuesday','Martedì','mar-teh-DEE','Days','beginner'),
(6,'Wednesday','Mercoledì','mehr-koh-leh-DEE','Days','beginner'),
(6,'Thursday','Giovedì','joh-veh-DEE','Days','beginner'),
(6,'Friday','Venerdì','veh-nehr-DEE','Days','beginner'),
(6,'Saturday','Sabato','SAH-bah-toh','Days','beginner'),
(6,'Sunday','Domenica','doh-MEH-nee-kah','Days','beginner'),
(6,'One','Uno','OO-noh','Numbers','beginner'),
(6,'Two','Due','DOO-eh','Numbers','beginner'),
(6,'Three','Tre','treh','Numbers','beginner'),
(6,'House','Casa','KAH-zah','Home','beginner'),
(6,'Family','Famiglia','fah-MEE-lyah','Family','beginner'),
(6,'Mother','Madre','MAH-dreh','Family','beginner'),
(6,'Father','Padre','PAH-dreh','Family','beginner'),
(6,'Brother','Fratello','frah-TEL-loh','Family','beginner'),
(6,'Sister','Sorella','soh-REL-lah','Family','beginner'),
(6,'Friend','Amico','ah-MEE-koh','Social','beginner'),
(6,'Book','Libro','LEE-broh','School','beginner'),
(6,'School','Scuola','SKWOH-lah','School','beginner'),
(6,'Car','Macchina','MAK-kee-nah','Transport','beginner'),
(6,'Train','Treno','TREH-noh','Transport','beginner');

-- PORTUGUESE extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(7,'Good night','Boa noite','BOH-ah NOY-tch','Greetings','beginner'),
(7,'Goodbye','Tchau','chow','Greetings','beginner'),
(7,'Yes','Sim','seen','Basics','beginner'),
(7,'No','Não','now','Basics','beginner'),
(7,'I am sorry','Desculpe','des-KUL-peh','Phrases','beginner'),
(7,'Excuse me','Com licença','kom lee-SEN-sah','Phrases','beginner'),
(7,'Help','Ajuda','ah-ZHOO-dah','Emergency','beginner'),
(7,'Doctor','Médico','MEH-jee-koo','Health','intermediate'),
(7,'Hospital','Hospital','os-pee-TAL','Health','intermediate'),
(7,'Monday','Segunda-feira','seh-GOON-dah FAY-rah','Days','beginner'),
(7,'Tuesday','Terça-feira','TEHR-sah FAY-rah','Days','beginner'),
(7,'Wednesday','Quarta-feira','KWAHR-tah FAY-rah','Days','beginner'),
(7,'Thursday','Quinta-feira','KEEN-tah FAY-rah','Days','beginner'),
(7,'Friday','Sexta-feira','SESH-tah FAY-rah','Days','beginner'),
(7,'Saturday','Sábado','SAH-bah-doo','Days','beginner'),
(7,'Sunday','Domingo','doh-MING-goo','Days','beginner'),
(7,'One','Um','oom','Numbers','beginner'),
(7,'Two','Dois','doys','Numbers','beginner'),
(7,'Three','Três','treys','Numbers','beginner'),
(7,'House','Casa','KAH-zah','Home','beginner'),
(7,'Family','Família','fah-MEE-lyah','Family','beginner'),
(7,'Mother','Mãe','mayn','Family','beginner'),
(7,'Father','Pai','pai','Family','beginner'),
(7,'Brother','Irmão','eer-MOWN','Family','beginner'),
(7,'Sister','Irmã','eer-MAH','Family','beginner'),
(7,'Friend','Amigo','ah-MEE-goo','Social','beginner'),
(7,'Book','Livro','LEE-vroo','School','beginner'),
(7,'School','Escola','es-KOH-lah','School','beginner'),
(7,'Car','Carro','KAH-hoo','Transport','beginner'),
(7,'Train','Trem','tren','Transport','beginner');

-- ARABIC extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(8,'Good night','تصبح على خير','tas-BAH ala KHAYR','Greetings','beginner'),
(8,'Goodbye','مع السلامة','ma-as-sa-LA-mah','Greetings','beginner'),
(8,'Yes','نعم','na-AM','Basics','beginner'),
(8,'No','لا','la','Basics','beginner'),
(8,'I am sorry','آسف','AH-sif','Phrases','beginner'),
(8,'Excuse me','عفواً','af-WAN','Phrases','beginner'),
(8,'Help','مساعدة','mu-SA-a-dah','Emergency','beginner'),
(8,'Doctor','طبيب','ta-BEEB','Health','intermediate'),
(8,'Hospital','مستشفى','mus-TASH-fa','Health','intermediate'),
(8,'Monday','الاثنين','al-IT-nayn','Days','beginner'),
(8,'Tuesday','الثلاثاء','ath-thu-LA-tha','Days','beginner'),
(8,'Wednesday','الأربعاء','al-ar-bi-AA','Days','beginner'),
(8,'Thursday','الخميس','al-kha-MEES','Days','beginner'),
(8,'Friday','الجمعة','al-JUM-ah','Days','beginner'),
(8,'Saturday','السبت','as-SABT','Days','beginner'),
(8,'Sunday','الأحد','al-A-had','Days','beginner'),
(8,'One','واحد','WAH-hid','Numbers','beginner'),
(8,'Two','اثنان','ith-NAN','Numbers','beginner'),
(8,'Three','ثلاثة','tha-LA-tha','Numbers','beginner'),
(8,'House','بيت','bayt','Home','beginner'),
(8,'Family','عائلة','A-i-lah','Family','beginner'),
(8,'Mother','أم','umm','Family','beginner'),
(8,'Father','أب','ab','Family','beginner'),
(8,'Brother','أخ','akh','Family','beginner'),
(8,'Sister','أخت','ukht','Family','beginner'),
(8,'Friend','صديق','sa-DEEK','Social','beginner'),
(8,'Book','كتاب','ki-TAB','School','beginner'),
(8,'School','مدرسة','mad-RA-sah','School','beginner'),
(8,'Car','سيارة','say-YA-rah','Transport','beginner'),
(8,'Train','قطار','qi-TAR','Transport','beginner');

-- HINDI extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(9,'Good night','शुभ रात्रि','shubh RAT-ri','Greetings','beginner'),
(9,'Goodbye','अलविदा','al-vi-DA','Greetings','beginner'),
(9,'Yes','हाँ','haan','Basics','beginner'),
(9,'No','नहीं','na-HIN','Basics','beginner'),
(9,'I am sorry','मुझे माफ करें','mu-JHE maaf ka-REN','Phrases','beginner'),
(9,'Excuse me','क्षमा करें','ksha-MA ka-REN','Phrases','beginner'),
(9,'Help','मदद','ma-DAD','Emergency','beginner'),
(9,'Doctor','डॉक्टर','DOK-tar','Health','intermediate'),
(9,'Hospital','अस्पताल','as-pa-TAL','Health','intermediate'),
(9,'Monday','सोमवार','som-VAR','Days','beginner'),
(9,'Tuesday','मंगलवार','man-gal-VAR','Days','beginner'),
(9,'Wednesday','बुधवार','budh-VAR','Days','beginner'),
(9,'Thursday','गुरुवार','gu-ru-VAR','Days','beginner'),
(9,'Friday','शुक्रवार','shuk-ra-VAR','Days','beginner'),
(9,'Saturday','शनिवार','sha-ni-VAR','Days','beginner'),
(9,'Sunday','रविवार','ra-vi-VAR','Days','beginner'),
(9,'One','एक','EK','Numbers','beginner'),
(9,'Two','दो','do','Numbers','beginner'),
(9,'Three','तीन','teen','Numbers','beginner'),
(9,'House','घर','ghar','Home','beginner'),
(9,'Family','परिवार','pa-ri-VAR','Family','beginner'),
(9,'Mother','माँ','maa','Family','beginner'),
(9,'Father','पिता','pi-TA','Family','beginner'),
(9,'Brother','भाई','bhai','Family','beginner'),
(9,'Sister','बहन','ba-HEN','Family','beginner'),
(9,'Friend','दोस्त','dost','Social','beginner'),
(9,'Book','किताब','ki-TAB','School','beginner'),
(9,'School','स्कूल','is-KUL','School','beginner'),
(9,'Car','कार','kar','Transport','beginner'),
(9,'Train','ट्रेन','TRen','Transport','beginner');

-- KOREAN extended
INSERT IGNORE INTO vocabulary (language_id, english, translation, pronunciation, category, difficulty) VALUES
(10,'Good night','잘 자요','jal JA-yo','Greetings','beginner'),
(10,'Goodbye','안녕히 가세요','an-NYONG-hi ga-se-yo','Greetings','beginner'),
(10,'Yes','네','ne','Basics','beginner'),
(10,'No','아니요','a-NI-yo','Basics','beginner'),
(10,'I am sorry','죄송합니다','joe-SONG-ham-ni-da','Phrases','beginner'),
(10,'Excuse me','실례합니다','sil-LYE-ham-ni-da','Phrases','beginner'),
(10,'Help','도움','DO-um','Emergency','beginner'),
(10,'Doctor','의사','UI-sa','Health','intermediate'),
(10,'Hospital','병원','BYONG-won','Health','intermediate'),
(10,'Monday','월요일','wol-YO-il','Days','beginner'),
(10,'Tuesday','화요일','hwa-YO-il','Days','beginner'),
(10,'Wednesday','수요일','su-YO-il','Days','beginner'),
(10,'Thursday','목요일','mo-KYO-il','Days','beginner'),
(10,'Friday','금요일','ku-MYO-il','Days','beginner'),
(10,'Saturday','토요일','to-YO-il','Days','beginner'),
(10,'Sunday','일요일','il-YO-il','Days','beginner'),
(10,'One','일','il','Numbers','beginner'),
(10,'Two','이','i','Numbers','beginner'),
(10,'Three','삼','sam','Numbers','beginner'),
(10,'House','집','jip','Home','beginner'),
(10,'Family','가족','KA-jok','Family','beginner'),
(10,'Mother','어머니','o-MO-ni','Family','beginner'),
(10,'Father','아버지','a-BO-ji','Family','beginner'),
(10,'Brother','형제','HYONG-je','Family','beginner'),
(10,'Sister','자매','ja-MAE','Family','beginner'),
(10,'Friend','친구','CHIN-gu','Social','beginner'),
(10,'Book','책','chaek','School','beginner'),
(10,'School','학교','HAK-gyo','School','beginner'),
(10,'Car','자동차','ja-DONG-cha','Transport','beginner'),
(10,'Train','기차','KI-cha','Transport','beginner');
