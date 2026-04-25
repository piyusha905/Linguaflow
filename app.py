from flask import Flask, render_template, request, jsonify, session, redirect, url_for
from flask_mysqldb import MySQL
import MySQLdb.cursors
import hashlib
import os
import random
import json
from functools import wraps

app = Flask(__name__)
app.secret_key = 'linguaflow_secret_key_2025'

# ── MySQL Config (works locally AND on Railway) ────────────────────────────────
app.config['MYSQL_HOST']       = os.environ.get('MYSQL_HOST', 'localhost')
app.config['MYSQL_USER']       = os.environ.get('MYSQL_USER', 'root')
app.config['MYSQL_PASSWORD']   = os.environ.get('MYSQL_PASSWORD', '123456789')  # <── Set your local password here
app.config['MYSQL_DB']         = os.environ.get('MYSQL_DB', 'linguaflow')
app.config['MYSQL_PORT']       = int(os.environ.get('MYSQL_PORT', 3306))
app.config['MYSQL_CURSORCLASS'] = 'DictCursor'

mysql = MySQL(app)

def hash_password(password):
    return hashlib.sha256(password.encode()).hexdigest()

def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if 'user_id' not in session:
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated

def upsert_progress(cur, user_id, language_id):
    cur.execute("""
        INSERT INTO progress (user_id, language_id, last_active)
        VALUES (%s, %s, CURDATE())
        ON DUPLICATE KEY UPDATE last_active = CURDATE()
    """, (user_id, language_id))

# ─────────────────────────────────────────────
# AUTH
# ─────────────────────────────────────────────
@app.route('/')
def index():
    if 'user_id' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    error = None
    if request.method == 'POST':
        username = request.form['username'].strip()
        password = hash_password(request.form['password'])
        cur = mysql.connection.cursor()
        cur.execute("SELECT * FROM users WHERE username=%s AND password=%s", (username, password))
        user = cur.fetchone()
        cur.close()
        if user:
            session['user_id'] = user['id']
            session['username'] = user['username']
            return redirect(url_for('dashboard'))
        error = 'Invalid username or password.'
    return render_template('login.html', error=error)

@app.route('/register', methods=['GET', 'POST'])
def register():
    error = None
    if request.method == 'POST':
        username = request.form['username'].strip()
        email    = request.form['email'].strip()
        password = hash_password(request.form['password'])
        cur = mysql.connection.cursor()
        cur.execute("SELECT id FROM users WHERE username=%s OR email=%s", (username, email))
        if cur.fetchone():
            error = 'Username or email already exists.'
        else:
            cur.execute("INSERT INTO users (username, email, password) VALUES (%s,%s,%s)",
                        (username, email, password))
            mysql.connection.commit()
            user_id = cur.lastrowid
            cur.close()
            session['user_id'] = user_id
            session['username'] = username
            return redirect(url_for('dashboard'))
        cur.close()
    return render_template('register.html', error=error)

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('login'))

# ─────────────────────────────────────────────
# DASHBOARD
# ─────────────────────────────────────────────
@app.route('/dashboard')
@login_required
def dashboard():
    user_id = session['user_id']
    cur = mysql.connection.cursor()
    cur.execute("""
        SELECT l.id, l.name, l.flag, l.code,
               COALESCE(p.words_learned,0)   AS words_learned,
               COALESCE(p.quiz_score_avg,0)  AS quiz_score_avg,
               COALESCE(p.speech_attempts,0) AS speech_attempts,
               COALESCE(p.streak_days,0)     AS streak_days
        FROM languages l
        LEFT JOIN progress p ON p.language_id=l.id AND p.user_id=%s
        ORDER BY l.name
    """, (user_id,))
    lang_stats = cur.fetchall()

    cur.execute("""
        SELECT q.score, q.total, l.name AS lang, l.flag,
               ROUND(q.score/q.total*100) AS pct, q.created_at
        FROM quiz_results q JOIN languages l ON l.id=q.language_id
        WHERE q.user_id=%s ORDER BY q.created_at DESC LIMIT 8
    """, (user_id,))
    recent_quizzes = cur.fetchall()

    cur.execute("""
        SELECT sr.score, sr.spoken_text, l.name AS lang, l.flag, sr.created_at
        FROM speech_results sr JOIN languages l ON l.id=sr.language_id
        WHERE sr.user_id=%s ORDER BY sr.created_at DESC LIMIT 6
    """, (user_id,))
    recent_speech = cur.fetchall()
    cur.close()

    return render_template('dashboard.html',
                           lang_stats=lang_stats,
                           recent_quizzes=recent_quizzes,
                           recent_speech=recent_speech)

# ─────────────────────────────────────────────
# LANGUAGE HUB
# ─────────────────────────────────────────────
@app.route('/language/<int:lang_id>')
@login_required
def language_hub(lang_id):
    cur = mysql.connection.cursor()
    cur.execute("SELECT * FROM languages WHERE id=%s", (lang_id,))
    lang = cur.fetchone()
    user_id = session['user_id']
    cur.execute("""
        SELECT COALESCE(words_learned,0) AS words_learned,
               COALESCE(quiz_score_avg,0) AS quiz_score_avg,
               COALESCE(speech_attempts,0) AS speech_attempts
        FROM progress WHERE user_id=%s AND language_id=%s
    """, (user_id, lang_id))
    prog = cur.fetchone() or {'words_learned': 0, 'quiz_score_avg': 0, 'speech_attempts': 0}
    cur.close()
    return render_template('language_hub.html', lang=lang, prog=prog)

# ─────────────────────────────────────────────
# FLASHCARDS
# ─────────────────────────────────────────────
@app.route('/flashcards/<int:lang_id>')
@login_required
def flashcards(lang_id):
    cur = mysql.connection.cursor()
    cur.execute("SELECT * FROM languages WHERE id=%s", (lang_id,))
    lang = cur.fetchone()
    cur.execute("SELECT DISTINCT category FROM vocabulary WHERE language_id=%s ORDER BY category", (lang_id,))
    categories = [r['category'] for r in cur.fetchall()]
    cur.close()
    return render_template('flashcards.html', lang=lang, categories=categories)

@app.route('/api/flashcards/<int:lang_id>')
@login_required
def api_flashcards(lang_id):
    category   = request.args.get('category', '')
    difficulty = request.args.get('difficulty', '')
    cur = mysql.connection.cursor()
    query  = "SELECT * FROM vocabulary WHERE language_id=%s"
    params = [lang_id]
    if category:
        query += " AND category=%s"; params.append(category)
    if difficulty:
        query += " AND difficulty=%s"; params.append(difficulty)
    query += " ORDER BY RAND() LIMIT 20"
    cur.execute(query, params)
    cards = cur.fetchall()
    user_id = session['user_id']
    upsert_progress(cur, user_id, lang_id)
    cur.execute("""
        UPDATE progress SET words_learned = words_learned + %s
        WHERE user_id=%s AND language_id=%s
    """, (len(cards), user_id, lang_id))
    mysql.connection.commit()
    cur.close()
    return jsonify(cards)

@app.route('/api/flashcard/session', methods=['POST'])
@login_required
def save_flashcard_session():
    data    = request.get_json()
    user_id = session['user_id']
    cur     = mysql.connection.cursor()
    cur.execute("""
        INSERT INTO flashcard_sessions (user_id, language_id, cards_reviewed, cards_correct)
        VALUES (%s,%s,%s,%s)
    """, (user_id, data['language_id'], data['cards_reviewed'], data['cards_correct']))
    mysql.connection.commit()
    cur.close()
    return jsonify({'status': 'ok'})

# ─────────────────────────────────────────────
# QUIZ
# ─────────────────────────────────────────────
@app.route('/quiz/<int:lang_id>')
@login_required
def quiz(lang_id):
    cur = mysql.connection.cursor()
    cur.execute("SELECT * FROM languages WHERE id=%s", (lang_id,))
    lang = cur.fetchone()
    cur.execute("SELECT DISTINCT category FROM vocabulary WHERE language_id=%s ORDER BY category", (lang_id,))
    categories = [r['category'] for r in cur.fetchall()]
    cur.close()
    return render_template('quiz.html', lang=lang, categories=categories)

@app.route('/api/quiz/<int:lang_id>')
@login_required
def api_quiz(lang_id):
    category = request.args.get('category', '')
    cur      = mysql.connection.cursor()
    query    = "SELECT * FROM vocabulary WHERE language_id=%s"
    params   = [lang_id]
    if category:
        query += " AND category=%s"; params.append(category)
    query += " ORDER BY RAND() LIMIT 10"
    cur.execute(query, params)
    vocab = cur.fetchall()

    questions = []
    for v in vocab:
        cur2 = mysql.connection.cursor()
        cur2.execute("""
            SELECT translation FROM vocabulary
            WHERE language_id=%s AND id!=%s ORDER BY RAND() LIMIT 3
        """, (lang_id, v['id']))
        wrongs  = [r['translation'] for r in cur2.fetchall()]
        cur2.close()
        options = wrongs + [v['translation']]
        random.shuffle(options)
        questions.append({
            'id': v['id'], 'english': v['english'],
            'correct': v['translation'], 'options': options,
            'pronunciation': v['pronunciation'], 'category': v['category']
        })
    cur.close()
    return jsonify(questions)

@app.route('/api/quiz/submit', methods=['POST'])
@login_required
def submit_quiz():
    data    = request.get_json()
    user_id = session['user_id']
    lang_id = data['language_id']
    score   = data['score']
    total   = data['total']
    cur     = mysql.connection.cursor()
    cur.execute("""
        INSERT INTO quiz_results (user_id, language_id, score, total)
        VALUES (%s,%s,%s,%s)
    """, (user_id, lang_id, score, total))
    upsert_progress(cur, user_id, lang_id)
    cur.execute("""
        UPDATE progress SET
            quiz_score_avg = (SELECT AVG(score/total*100) FROM quiz_results
                              WHERE user_id=%s AND language_id=%s)
        WHERE user_id=%s AND language_id=%s
    """, (user_id, lang_id, user_id, lang_id))
    mysql.connection.commit()
    cur.close()
    return jsonify({'status': 'ok', 'score': score, 'total': total})

# ─────────────────────────────────────────────
# SPEECH PRACTICE
# ─────────────────────────────────────────────
@app.route('/speech/<int:lang_id>')
@login_required
def speech(lang_id):
    cur = mysql.connection.cursor()
    cur.execute("SELECT * FROM languages WHERE id=%s", (lang_id,))
    lang = cur.fetchone()
    cur.execute("SELECT DISTINCT category FROM speech_sentences WHERE language_id=%s ORDER BY category", (lang_id,))
    categories = [r['category'] for r in cur.fetchall()]
    cur.close()
    return render_template('speech.html', lang=lang, categories=categories)

@app.route('/api/speech/sentences/<int:lang_id>')
@login_required
def api_speech_sentences(lang_id):
    category   = request.args.get('category', '')
    difficulty = request.args.get('difficulty', '')
    cur    = mysql.connection.cursor()
    query  = "SELECT * FROM speech_sentences WHERE language_id=%s"
    params = [lang_id]
    if category:
        query += " AND category=%s"; params.append(category)
    if difficulty:
        query += " AND difficulty=%s"; params.append(difficulty)
    query += " ORDER BY RAND() LIMIT 10"
    cur.execute(query, params)
    sentences = cur.fetchall()
    cur.close()
    return jsonify(sentences)

@app.route('/api/speech/analyze', methods=['POST'])
@login_required
def analyze_speech():
    import unicodedata, re

    data          = request.get_json()
    spoken_text   = data.get('spoken_text', '').strip()
    expected_text = data.get('expected_text', '').strip()
    language_name = data.get('language_name', '')
    sentence_id   = data.get('sentence_id')
    lang_id       = data.get('language_id')
    user_id       = session['user_id']

    def normalize(text):
        # Lowercase, remove punctuation, normalize unicode accents
        text = text.lower().strip()
        text = unicodedata.normalize('NFKC', text)
        text = re.sub(r'[^\w\s]', '', text)
        return text

    def tokenize(text):
        return [w for w in normalize(text).split() if w]

    expected_words = tokenize(expected_text)
    spoken_words   = tokenize(spoken_text)

    # ── Word-level diff using simple alignment ──────────────────────────────
    word_analysis = []
    spoken_set    = spoken_words[:]

    correct_count = 0
    for word in expected_words:
        # Find closest match in spoken words
        matched = None
        for i, sw in enumerate(spoken_set):
            if sw == word:
                matched = spoken_set.pop(i)
                break

        if matched:
            correct_count += 1
            word_analysis.append({
                'word':      word,
                'status':    'correct',
                'spoken_as': matched,
                'tip':       None
            })
        else:
            # Check if a similar word was said (partial match for accented langs)
            partial = next((sw for sw in spoken_set if word[:3] in sw or sw[:3] in word), None)
            if partial:
                spoken_set.remove(partial)
                word_analysis.append({
                    'word':      word,
                    'status':    'mispronounced',
                    'spoken_as': partial,
                    'tip':       f'Try saying "{word}" more clearly'
                })
            else:
                word_analysis.append({
                    'word':      word,
                    'status':    'missing',
                    'spoken_as': None,
                    'tip':       f'This word was not detected — try saying "{word}" clearly'
                })

    # Mark any extra spoken words
    for extra in spoken_set:
        word_analysis.append({
            'word':      extra,
            'status':    'extra',
            'spoken_as': extra,
            'tip':       'This word was not in the expected sentence'
        })

    # ── Scores ──────────────────────────────────────────────────────────────
    total          = len(expected_words) if expected_words else 1
    overall_score  = round((correct_count / total) * 100)
    # Fluency: based on word count match
    len_diff       = abs(len(spoken_words) - len(expected_words))
    fluency_score  = max(0, 100 - (len_diff * 15))
    # Accent: slight penalty for partial matches
    mispr_count    = sum(1 for w in word_analysis if w['status'] == 'mispronounced')
    accent_score   = max(0, 100 - (mispr_count * 20))

    # ── Feedback message ────────────────────────────────────────────────────
    if overall_score == 100:
        overall_feedback = f"Perfect! You pronounced the entire {language_name} sentence correctly. Excellent work!"
        top_tip = "Keep practicing to build your speed and natural flow."
    elif overall_score >= 70:
        missing = [w['word'] for w in word_analysis if w['status'] in ('missing','mispronounced')]
        overall_feedback = f"Good job! You got most of the sentence right. Focus on: {', '.join(missing[:3])}."
        top_tip = f"Practice the word(s): {', '.join(missing[:2])} slowly, then speed up."
    elif overall_score >= 40:
        overall_feedback = f"Nice try! You got {correct_count} out of {total} words correct. Keep practicing!"
        top_tip = "Try listening to the sentence using the 🔊 button first, then repeat it."
    else:
        overall_feedback = f"Don't give up! Try listening to the sentence first with 🔊 then speak slowly word by word."
        top_tip = "Break the sentence into individual words and practice each one."

    feedback = {
        'overall_score':   overall_score,
        'accent_score':    accent_score,
        'fluency_score':   fluency_score,
        'word_analysis':   word_analysis,
        'overall_feedback': overall_feedback,
        'top_tip':         top_tip
    }

    # ── Save to DB ───────────────────────────────────────────────────────────
    cur = mysql.connection.cursor()
    cur.execute("""
        INSERT INTO speech_results (user_id, language_id, sentence_id, spoken_text, score, feedback)
        VALUES (%s,%s,%s,%s,%s,%s)
    """, (user_id, lang_id, sentence_id,
          spoken_text, overall_score, json.dumps(feedback)))
    upsert_progress(cur, user_id, lang_id)
    cur.execute("""
        UPDATE progress SET speech_attempts = speech_attempts + 1
        WHERE user_id=%s AND language_id=%s
    """, (user_id, lang_id))
    mysql.connection.commit()
    cur.close()
    return jsonify(feedback)

# ─────────────────────────────────────────────
# PROGRESS PAGE (full analytics)
# ─────────────────────────────────────────────
@app.route('/progress/<int:lang_id>')
@login_required
def progress_page(lang_id):
    user_id = session['user_id']
    cur = mysql.connection.cursor()
    cur.execute("SELECT * FROM languages WHERE id=%s", (lang_id,))
    lang = cur.fetchone()

    cur.execute("""
        SELECT COALESCE(words_learned,0) AS words_learned,
               COALESCE(quiz_score_avg,0) AS quiz_score_avg,
               COALESCE(speech_attempts,0) AS speech_attempts,
               COALESCE(streak_days,0) AS streak_days,
               last_active
        FROM progress WHERE user_id=%s AND language_id=%s
    """, (user_id, lang_id))
    prog = cur.fetchone() or {
        'words_learned': 0, 'quiz_score_avg': 0,
        'speech_attempts': 0, 'streak_days': 0, 'last_active': None
    }

    # Quiz history for chart (last 20)
    cur.execute("""
        SELECT ROUND(score/total*100) AS pct,
               DATE_FORMAT(created_at,'%%b %%d') AS label
        FROM quiz_results WHERE user_id=%s AND language_id=%s
        ORDER BY created_at ASC LIMIT 20
    """, (user_id, lang_id))
    quiz_chart = cur.fetchall()

    # Speech history for chart (last 20)
    cur.execute("""
        SELECT ROUND(score) AS pct,
               DATE_FORMAT(created_at,'%%b %%d') AS label
        FROM speech_results WHERE user_id=%s AND language_id=%s
        ORDER BY created_at ASC LIMIT 20
    """, (user_id, lang_id))
    speech_chart = cur.fetchall()

    # Category breakdown (quiz)
    cur.execute("""
        SELECT v.category,
               COUNT(*) AS total_q,
               SUM(CASE WHEN qr.score = qr.total THEN 1 ELSE 0 END) AS perfect
        FROM quiz_results qr
        JOIN vocabulary v ON v.language_id=qr.language_id
        WHERE qr.user_id=%s AND qr.language_id=%s
        GROUP BY v.category LIMIT 8
    """, (user_id, lang_id))
    cat_stats = cur.fetchall()

    # Best / worst speech scores
    cur.execute("""
        SELECT ss.sentence, ROUND(sr.score) AS score, sr.spoken_text, sr.created_at
        FROM speech_results sr
        JOIN speech_sentences ss ON ss.id=sr.sentence_id
        WHERE sr.user_id=%s AND sr.language_id=%s
        ORDER BY sr.score DESC LIMIT 5
    """, (user_id, lang_id))
    best_speech = cur.fetchall()

    cur.execute("""
        SELECT ss.sentence, ROUND(sr.score) AS score, sr.spoken_text, sr.created_at
        FROM speech_results sr
        JOIN speech_sentences ss ON ss.id=sr.sentence_id
        WHERE sr.user_id=%s AND sr.language_id=%s
        ORDER BY sr.score ASC LIMIT 5
    """, (user_id, lang_id))
    worst_speech = cur.fetchall()

    # Total vocab available
    cur.execute("SELECT COUNT(*) AS cnt FROM vocabulary WHERE language_id=%s", (lang_id,))
    total_vocab = cur.fetchone()['cnt']

    cur.close()
    return render_template('progress.html',
                           lang=lang, prog=prog,
                           quiz_chart=quiz_chart,
                           speech_chart=speech_chart,
                           cat_stats=cat_stats,
                           best_speech=best_speech,
                           worst_speech=worst_speech,
                           total_vocab=total_vocab)

# ─────────────────────────────────────────────
# PROGRESS API
# ─────────────────────────────────────────────
@app.route('/api/progress/<int:lang_id>')
@login_required
def api_progress(lang_id):
    user_id = session['user_id']
    cur     = mysql.connection.cursor()
    cur.execute("SELECT * FROM progress WHERE user_id=%s AND language_id=%s", (user_id, lang_id))
    prog = cur.fetchone()
    cur.execute("""
        SELECT score, total, ROUND(score/total*100) AS pct, created_at
        FROM quiz_results WHERE user_id=%s AND language_id=%s
        ORDER BY created_at DESC LIMIT 10
    """, (user_id, lang_id))
    quizzes = cur.fetchall()
    cur.execute("""
        SELECT score, spoken_text, created_at FROM speech_results
        WHERE user_id=%s AND language_id=%s ORDER BY created_at DESC LIMIT 10
    """, (user_id, lang_id))
    speeches = cur.fetchall()
    cur.close()
    return jsonify({'progress': prog, 'quizzes': quizzes, 'speeches': speeches})

# ─────────────────────────────────────────────
# LEADERBOARD
# ─────────────────────────────────────────────
@app.route('/leaderboard')
@login_required
def leaderboard():
    cur = mysql.connection.cursor()
    # Overall top users by total words learned + quiz avg
    cur.execute("""
        SELECT u.username,
               SUM(p.words_learned) AS total_words,
               ROUND(AVG(p.quiz_score_avg),1) AS avg_quiz,
               SUM(p.speech_attempts) AS total_speech,
               COUNT(DISTINCT p.language_id) AS lang_count
        FROM progress p JOIN users u ON u.id=p.user_id
        GROUP BY u.id, u.username
        ORDER BY total_words DESC, avg_quiz DESC
        LIMIT 20
    """)
    top_users = cur.fetchall()

    # Per-language top scorers
    cur.execute("""
        SELECT l.id, l.name, l.flag,
               u.username,
               ROUND(AVG(qr.score/qr.total*100),1) AS avg_score,
               COUNT(*) AS quiz_count
        FROM quiz_results qr
        JOIN users u ON u.id=qr.user_id
        JOIN languages l ON l.id=qr.language_id
        GROUP BY l.id, u.id
        HAVING quiz_count >= 1
        ORDER BY l.id, avg_score DESC
    """)
    raw = cur.fetchall()
    # Group by language, keep top 3
    lang_leaders = {}
    for row in raw:
        lid = row['id']
        if lid not in lang_leaders:
            lang_leaders[lid] = {'name': row['name'], 'flag': row['flag'], 'users': []}
        if len(lang_leaders[lid]['users']) < 3:
            lang_leaders[lid]['users'].append({'username': row['username'], 'avg_score': row['avg_score']})

    cur.close()
    return render_template('leaderboard.html',
                           top_users=top_users,
                           lang_leaders=list(lang_leaders.values()))

# ─────────────────────────────────────────────
# PROFILE
# ─────────────────────────────────────────────
@app.route('/profile', methods=['GET', 'POST'])
@login_required
def profile():
    user_id = session['user_id']
    error = success = None
    cur = mysql.connection.cursor()

    if request.method == 'POST':
        action = request.form.get('action')
        if action == 'change_password':
            old_pw  = hash_password(request.form['old_password'])
            new_pw  = hash_password(request.form['new_password'])
            cur.execute("SELECT id FROM users WHERE id=%s AND password=%s", (user_id, old_pw))
            if cur.fetchone():
                cur.execute("UPDATE users SET password=%s WHERE id=%s", (new_pw, user_id))
                mysql.connection.commit()
                success = 'Password updated successfully.'
            else:
                error = 'Current password is incorrect.'

    cur.execute("SELECT username, email, created_at FROM users WHERE id=%s", (user_id,))
    user = cur.fetchone()

    cur.execute("""
        SELECT SUM(p.words_learned) AS total_words,
               ROUND(AVG(p.quiz_score_avg),1) AS avg_quiz,
               SUM(p.speech_attempts) AS total_speech,
               COUNT(DISTINCT p.language_id) AS lang_count
        FROM progress p WHERE p.user_id=%s
    """, (user_id,))
    stats = cur.fetchone() or {'total_words':0,'avg_quiz':0,'total_speech':0,'lang_count':0}

    cur.execute("""
        SELECT l.name, l.flag, COALESCE(p.words_learned,0) AS words,
               COALESCE(p.quiz_score_avg,0) AS quiz_avg
        FROM languages l
        LEFT JOIN progress p ON p.language_id=l.id AND p.user_id=%s
        ORDER BY p.words_learned DESC NULLS LAST LIMIT 3
    """, (user_id,))
    top_langs = cur.fetchall()
    cur.close()

    return render_template('profile.html',
                           user=user, stats=stats,
                           top_langs=top_langs,
                           error=error, success=success)

# ─────────────────────────────────────────────
# VOCABULARY BROWSER
# ─────────────────────────────────────────────
@app.route('/vocab/<int:lang_id>')
@login_required
def vocab_browser(lang_id):
    cur = mysql.connection.cursor()
    cur.execute("SELECT * FROM languages WHERE id=%s", (lang_id,))
    lang = cur.fetchone()
    category  = request.args.get('category', '')
    difficulty = request.args.get('difficulty', '')
    search    = request.args.get('search', '')
    page      = int(request.args.get('page', 1))
    per_page  = 20
    offset    = (page - 1) * per_page

    query  = "SELECT * FROM vocabulary WHERE language_id=%s"
    params = [lang_id]
    if category:
        query += " AND category=%s"; params.append(category)
    if difficulty:
        query += " AND difficulty=%s"; params.append(difficulty)
    if search:
        query += " AND (english LIKE %s OR translation LIKE %s)"
        params += [f'%{search}%', f'%{search}%']

    count_q = query.replace("SELECT *", "SELECT COUNT(*) AS cnt")
    cur.execute(count_q, params)
    total = cur.fetchone()['cnt']

    query += f" ORDER BY category, english LIMIT {per_page} OFFSET {offset}"
    cur.execute(query, params)
    words = cur.fetchall()

    cur.execute("SELECT DISTINCT category FROM vocabulary WHERE language_id=%s ORDER BY category", (lang_id,))
    categories = [r['category'] for r in cur.fetchall()]
    cur.close()

    total_pages = (total + per_page - 1) // per_page
    return render_template('vocab_browser.html',
                           lang=lang, words=words,
                           categories=categories,
                           category=category, difficulty=difficulty,
                           search=search, page=page,
                           total_pages=total_pages, total=total)

# ─────────────────────────────────────────────
# JINJA2 CUSTOM FILTERS
# ─────────────────────────────────────────────
@app.template_filter('enumerate')
def jinja_enumerate(iterable):
    return list(enumerate(iterable))

if __name__ == '__main__':
    app.run(debug=True, port=5000)
