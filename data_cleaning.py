import pandas as pd

# Load dataset
data = pd.read_excel("Delinquency_prediction_dataset.xlsx")

# -------------------------------
# 1. Handle Missing Values
# -------------------------------
data = data.fillna({
    "Income": data["Income"].median(),
    "Credit_Score": data["Credit_Score"].median(),
    "Credit_Utilization": data["Credit_Utilization"].median(),
    "Missed_Payments": data["Missed_Payments"].median()
})

# -------------------------------
# 2. Create Risk Category
# -------------------------------
data["Risk_Category"] = data.apply(
    lambda x: "High Risk" if x["Credit_Utilization"] > 0.7 and x["Missed_Payments"] >= 3 else "Low Risk",
    axis=1
)

# -------------------------------
# 3. Create Delinquency Status
# -------------------------------
data["Delinquency_Status"] = (data["Missed_Payments"] >= 3).astype(int)

# -------------------------------
# 4. Convert Month Columns (Optional - keep clean)
# -------------------------------
month_cols = ["Month_1","Month_2","Month_3","Month_4","Month_5","Month_6"]

for col in month_cols:
    data[col] = data[col].astype(str)

# -------------------------------
# 5. Save Clean Dataset
# -------------------------------
data.to_csv("cleaned_credit_data.csv", index=False)

print("✅ Cleaned dataset saved as cleaned_credit_data.csv")