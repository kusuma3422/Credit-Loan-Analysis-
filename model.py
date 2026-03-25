import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, classification_report

# Load dataset
data = pd.read_excel("Delinquency_prediction_dataset.xlsx")

print(data.head())

# Create target variable (1 = High risk, 0 = Low risk)
data["Delinquency_Status"] = (data["Missed_Payments"] >= 3).astype(int)

# Select features
features = ["Income", "Credit_Utilization", "Missed_Payments"]
target = "Delinquency_Status"

X = data[features]
y = data[target]

# Handle missing values
X = X.fillna(X.median())

# Train-test split
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

# Scale features
scaler = StandardScaler()
X_train = scaler.fit_transform(X_train)
X_test = scaler.transform(X_test)

# Train model
model = LogisticRegression()
model.fit(X_train, y_train)

# Predictions
predictions = model.predict(X_test)

# Evaluation
accuracy = accuracy_score(y_test, predictions)
print("Model Accuracy:", accuracy)
print(classification_report(y_test, predictions))