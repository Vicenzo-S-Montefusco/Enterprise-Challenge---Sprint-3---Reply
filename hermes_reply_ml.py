# hermes_reply_ml.py
import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, confusion_matrix, classification_report
import matplotlib.pyplot as plt

df = pd.read_csv("ml_dataset_wide.csv", parse_dates=["reading_ts"])
features = ["Temperature", "Vibration", "Current"]
X = df[features].values
y = df["overheat_risk"].values

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=7, stratify=y)

scaler = StandardScaler()
X_train_sc = scaler.fit_transform(X_train)
X_test_sc = scaler.transform(X_test)

clf = LogisticRegression(max_iter=1000)
clf.fit(X_train_sc, y_train)
y_pred = clf.predict(X_test_sc)

acc = accuracy_score(y_test, y_pred)
cm = confusion_matrix(y_test, y_pred)
print("Accuracy:", acc)
print("Confusion Matrix:\n", cm)
print("Classification Report:\n", classification_report(y_test, y_pred))

plt.figure(figsize=(5,4))
plt.imshow(cm, interpolation='nearest')
plt.title("Confusion Matrix - Overheat Risk")
plt.xlabel("Predicted")
plt.ylabel("Actual")
for (i, j), z in np.ndenumerate(cm):
    plt.text(j, i, str(z), ha='center', va='center')
plt.tight_layout()
plt.savefig("confusion_matrix.png", dpi=150)

subset = df.iloc[:300].copy()
plt.figure(figsize=(8,4))
plt.plot(subset["reading_ts"], subset["Temperature"])
risk_ts = subset[subset["overheat_risk"] == 1]["reading_ts"]
risk_temp = subset[subset["overheat_risk"] == 1]["Temperature"]
plt.scatter(risk_ts, risk_temp)
plt.title("Temperature over time (with risk events)")
plt.xlabel("Timestamp")
plt.ylabel("Temperature (C)")
plt.tight_layout()
plt.savefig("temperature_timeseries.png", dpi=150)
