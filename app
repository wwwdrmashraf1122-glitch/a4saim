from flask import Flask, render_template, request, jsonify
import requests
import threading
import time
import random

app = Flask(__name__)

# Ye dictionary campaigns ka live data save karegi
campaigns = {}

def smm_request(url, key, service, link, qty):
    payload = {'key': key, 'action': 'add', 'service': service, 'link': link, 'quantity': qty}
    try:
        r = requests.post(url, data=payload, timeout=10)
        return r.json()
    except:
        return {"error": "Connection failed"}

def organic_processor(data):
    link = data['link']
    url = data['api_url']
    key = data['api_key']
    total_views = int(data['views'])
    s = data['services']
    
    campaigns[link] = {"status": "Running", "sent": 0, "logs": []}
    
    sent_views = 0
    while sent_views < total_views:
        # 1. Random Views Batch (Organic Path: 34, 57, 67...)
        batch = random.randint(30, 85)
        if sent_views + batch > total_views:
            batch = total_views - sent_views
            
        smm_request(url, key, s['v'], link, batch)
        sent_views += batch
        campaigns[link]["sent"] = sent_views
        campaigns[link]["logs"].append(f"✅ {batch} Views sent. (Total: {sent_views})")

        # 2. Auto Engagement Logic (Likes, Comments, Reposts, Favorites)
        if random.random() > 0.4:  # 60% Chance of engagement
            engagement_logs = []
            
            # Likes (Ratio 10%)
            l_qty = random.randint(5, 12)
            smm_request(url, key, s['l'], link, l_qty)
            engagement_logs.append(f"❤️ {l_qty}")

            # Favorites/Reposts
            f_qty = random.randint(2, 6)
            smm_request(url, key, s['f'], link, f_qty)
            smm_request(url, key, s['r'], link, f_qty)
            engagement_logs.append(f"⭐🔄 {f_qty}")

            # Comments
            if s['c']:
                smm_request(url, key, s['c'], link, 1)
                engagement_logs.append("💬 1")

            campaigns[link]["logs"].append(f"✨ Engagement: {', '.join(engagement_logs)}")

        # 3. Organic Delay (Wait between 45 to 120 seconds)
        wait_time = random.randint(45, 120)
        campaigns[link]["logs"].append(f"⏳ Waiting {wait_time}s for next path...")
        time.sleep(wait_time)

    campaigns[link]["status"] = "Completed"

@app.route('/')
def home():
    return render_template('index.html')

@app.route('/start', methods=['POST'])
def start():
    data = request.json
    threading.Thread(target=organic_processor, args=(data,)).start()
    return jsonify({"msg": "Campaign Started"})

@app.route('/status')
def status():
    return jsonify(campaigns)

if __name__ == '__main__':
    app.run(debug=True)