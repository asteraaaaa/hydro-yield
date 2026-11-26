# 🌱 HydroYield — AIoT Yield Decision Support for NFT Hydroponics

HydroYield predicts the final lettuce yield of an NFT (Nutrient Film Technique) hydroponic system from **its first week of sensor data**, so growers can act while there is still time.

It is a full-stack web app: a **FastAPI** backend serving machine learning models and a **React** dashboard. It streams simulated IoT telemetry, turns it into early-growth features, and returns a yield estimate, a yield category, a growth-pattern cluster and recommendations.

📄 **Report:** [`docs/CSC4704 Report.pdf`](docs/CSC4704%20Report.pdf), *AIoT-Enabled Yield Prediction and Decision Support in NFT Hydroponic Farming* (IEEE format, CSC4704 group project, Universiti Putra Malaysia)

🔗 **Where the models come from:** [**NFT_Hydroponic**](https://github.com/asteraaaaa/NFT_Hydroponic), our CSC4600 Data Mining project, built the data fusion pipeline and trained the models used here.

![Manual prediction: yield estimate, yield category, growth-pattern cluster and stability](docs/images/manual-prediction.jpg)

---

## ✨ Features

| Page | What it does |
| --- | --- |
| **Dashboard** | Live sensor cards (air and water temperature, pH, EC, TDS, light, humidity), time-series charts (24 h to 14 d), and a stability score. Six simulation scenarios: Stable Farm, pH Drift, Heat Stress, Nutrient Dilution, Light Spike, Random Noise. |
| **Manual Predict** | Enter 7-day average conditions and get a yield estimate (g), a Low / Medium / High category with confidence, the growth-pattern cluster, feature importance and ranked recommendations. |
| **Auto Predict** | Computes the 7-day features from the recorded telemetry and predicts from them. |
| **History** | Past analyses, saved in a local SQLite database. |

**Demo Mode** (on by default) runs the whole UI with mock data in the browser, so the app can be shown without the backend. Untick it to use the real models.

![Live dashboard with sensor readings, stability score and time-series history](docs/images/dashboard.jpg)

---

## 🧠 Models

Trained in [NFT_Hydroponic](https://github.com/asteraaaaa/NFT_Hydroponic) (`Phase05_Model_Building`) on the [HydroGrowNet](https://data.mendeley.com/datasets/g6cm3v3wdp/5) experiments. Inputs are seven Day-7 sensor means: pH, EC, TDS, water temperature, light, relative humidity and air temperature.

| File (`backend/models/`) | Model | Output |
| --- | --- | --- |
| `rf_yield_regressor_v1.pkl` | Random Forest regressor | final yield in grams |
| `rf_yield_classifier_v1.pkl` | Random Forest classifier | Low / Medium / High, with class probabilities |
| `yield_class_thresholds.pkl` | yield cut-offs used to label the classes in training | 101.4 g and 280 g |
| `kmeans_growth_clusters_v1.pkl` | K-Means, 4 clusters (on the raw sensor means) | growth-pattern profile |
| `scaler_v1.pkl` | StandardScaler exported with the models | loaded at startup, not used for prediction |

In the report's evaluation, the Random Forest reached **MAE ≈ 22 g, RMSE ≈ 29 g**, and the accuracy did not improve when using Day 14 instead of Day 7. That is why HydroYield predicts after one week.

---

## 🏗️ Architecture

```
React + Vite (src/)  ──HTTP/JSON──►  FastAPI (backend/main.py)
  Dashboard                           ├─ telemetry_generator   simulated sensor streams
  Manual / Auto Predict               ├─ feature_aggregator    7-day feature vectors
  History                             ├─ model_loader          scikit-learn models (.pkl)
  services/api.ts  (real backend)     ├─ stability_scorer      sensor stability score
  services/mockApi.ts (demo mode)     ├─ cluster_interpreter   cluster labels and advice
                                      ├─ recommendations_engine
                                      └─ database/db_manager   SQLite history
```

The report proposes a four-layer AIoT design: ESP32 sensing, edge connectivity, cloud ingestion, and an application layer. This repository implements the **application layer**, with simulated telemetry standing in for live sensors.

* Full endpoint reference: [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md)
* System design: [`docs/SYSTEM_DESIGN.md`](docs/SYSTEM_DESIGN.md)
* Interactive API docs while the backend runs: http://localhost:8000/docs

---

## 🚀 Run It

**Requirements:** Node.js 18+ and Python 3.10+.

**1. Frontend**

```bash
npm install
npm run dev            # http://localhost:5173 (Demo Mode works without the backend)
```

**2. Backend** (in a second terminal, from the repository root)

```bash
./run-backend.sh       # creates backend/venv, installs requirements, starts the API
```

Or start it manually:

```bash
python -m venv backend/venv
source backend/venv/bin/activate        # Windows: backend\venv\Scripts\activate
pip install -r backend/requirements.txt
uvicorn backend.main:app --reload --port 8000
```

Then untick **Demo Mode** in the app. Set `VITE_API_URL` if the backend is not on `http://localhost:8000`.

| Command | |
| --- | --- |
| `npm run build` | type-check and build into `dist/` |
| `npm run typecheck` | TypeScript check only |
| `npm run preview` | serve the production build |

---

## 📂 Project Structure

```
├── backend/
│   ├── main.py              # FastAPI app and endpoints
│   ├── models/              # trained models (.pkl) + model_loader.py
│   ├── services/            # telemetry, features, stability, clusters, recommendations
│   ├── schemas/             # request / response models
│   ├── database/            # SQLite history (backend/data/, created at runtime)
│   └── requirements.txt
├── src/
│   ├── app/                 # App.tsx and the four pages
│   ├── components/          # cards, charts and controls
│   ├── services/            # api.ts (backend) and mockApi.ts (demo mode)
│   └── types/
├── docs/                    # report, API contract, system design, screenshots
├── run-backend.sh
└── run-frontend.sh
```

---

## ⚠️ Disclaimer

HydroYield is a decision-support prototype. It does not control equipment, and its predictions come from experiment data, so treat them as guidance rather than guarantees.

## 👥 Team

* Nurul Izzah Mardhiyyah Binti Mahmud
* Filzah Irdina Binti Ramdan
* Hariani Prahana Binti Moh Ramli
* Adibah Nawal Binti Muhammad Lukman

## 📜 Licence

[MIT](LICENSE)
