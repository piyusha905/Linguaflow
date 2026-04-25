# 🌐 LinguaFlow — Language Learning Web App

A full-featured language learning platform with AI-powered pronunciation feedback,
vocabulary flashcards, quizzes, and progress tracking.

---

## 🗂️ Project Structure

```
linguaflow/
├── app.py                  ← Flask backend (all routes + API)
├── schema.sql              ← MySQL database schema + seed data
├── requirements.txt        ← Python dependencies
├── .env.example            ← Rename to .env and fill your keys
├── templates/
│   ├── base.html           ← Shared navbar/layout
│   ├── login.html
│   ├── register.html
│   ├── dashboard.html
│   ├── language_hub.html
│   ├── flashcards.html
│   ├── quiz.html
│   └── speech.html         ← AI pronunciation practice
└── static/
    ├── css/main.css
    └── js/main.js
```

---

## ⚙️ Prerequisites

| Tool | Download |
|------|----------|
| Python 3.10+ | https://www.python.org/downloads/ |
| MySQL 8.0+ | https://dev.mysql.com/downloads/installer/ |
| Google Chrome | Required for Web Speech API |

---

## 🚀 Setup Instructions (Windows CMD)

### Step 1 — Clone / save the project
Save the entire `linguaflow` folder to your Desktop or any folder, e.g.:
```
C:\Users\YourName\Desktop\linguaflow
```

### Step 2 — Set up MySQL database
Open MySQL command line or MySQL Workbench and run:
```bash
mysql -u root -p < schema.sql
```
Or copy-paste schema.sql contents into MySQL Workbench and execute.

### Step 3 — Configure your credentials
Copy `.env.example` to `.env` and edit:
```
MYSQL_PASSWORD=your_mysql_password
OPENAI_API_KEY=sk-xxxxxxxxxxxxxxxx
```

Also update `app.py` line 14:
```python
app.config['MYSQL_PASSWORD'] = 'your_mysql_password'
```
And line 19:
```python
OPENAI_API_KEY = os.environ.get('OPENAI_API_KEY', 'sk-your-key-here')
```

### Step 4 — Install Python dependencies
Open CMD in the project folder:
```cmd
cd C:\Users\YourName\Desktop\linguaflow
pip install -r requirements.txt
```

> **If mysqlclient fails on Windows**, use:
> ```cmd
> pip install mysqlclient --only-binary :all:
> ```
> or install via: https://www.lfd.uci.edu/~gohlke/pythonlibs/#mysqlclient

### Step 5 — Run the app
```cmd
python app.py
```

### Step 6 — Open in Chrome
```
http://localhost:5000
```

> ⚠️ **Use Google Chrome** — Speech recognition requires the Web Speech API which only works in Chrome.

---

## 🌍 Supported Languages (10)

| # | Language    | Code  |
|---|-------------|-------|
| 1 | Spanish     | es-ES |
| 2 | French      | fr-FR |
| 3 | German      | de-DE |
| 4 | Japanese    | ja-JP |
| 5 | Mandarin    | zh-CN |
| 6 | Italian     | it-IT |
| 7 | Portuguese  | pt-BR |
| 8 | Arabic      | ar-SA |
| 9 | Hindi       | hi-IN |
|10 | Korean      | ko-KR |

---

## 🎙️ How Speech Pronunciation Works

1. User opens any language → **Speech Practice**
2. A sentence is shown in the target language with its English meaning
3. User clicks **🔊** to hear the correct pronunciation (browser TTS)
4. User clicks the microphone and speaks
5. **Web Speech API** captures and transcribes the audio
6. Transcript is sent to **GPT-4o** which:
   - Compares word-by-word to the expected sentence
   - Scores Overall / Accent / Fluency (0–100)
   - Highlights each word: ✅ correct / ❌ mispronounced / ⚠️ missing
   - Provides per-word pronunciation tips
   - Gives overall coaching feedback + top tip
7. Results saved to MySQL for progress tracking

---

## 📊 Features

| Feature | Description |
|---------|-------------|
| 🔐 Auth | Register/login with hashed passwords |
| 🌍 10 Languages | Full vocabulary + sentences for each |
| 🃏 Flashcards | Flip cards with pronunciation hints, category filters |
| 🧠 Quiz | Multiple choice with instant feedback + score tracking |
| 🎙️ Speech | Real-time AI pronunciation feedback (GPT-4o) |
| 📊 Dashboard | Per-language stats, recent quizzes, speech history |

---

## 🔑 API Keys Needed

| Key | Where to get | Required |
|-----|--------------|----------|
| OpenAI API Key | https://platform.openai.com/api-keys | Yes (for speech feedback) |

> The app runs without an OpenAI key but Speech Practice will show an error.
> Flashcards, Quizzes, and Dashboard work without any API key.

---

## 🐛 Common Issues

**`ModuleNotFoundError: flask_mysqldb`**
→ Run: `pip install flask-mysqldb`

**`OperationalError: Can't connect to MySQL`**
→ Make sure MySQL service is running. Check MYSQL_PASSWORD in app.py.

**Speech not working**
→ Must use Google Chrome. Allow microphone access when prompted.

**`openai.AuthenticationError`**
→ Your OPENAI_API_KEY is invalid or not set. Check `.env` and `app.py`.
