import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, accuracy_score
from imblearn.over_sampling import SMOTE
import joblib

# 1. قراءة الملف
file_name = 'genetic_disease_dataset.csv'
df = pd.read_csv(file_name)

# 2. تنظيف البيانات
selected_columns = ['Age', 'Family_History', 'Hemoglobin', 'Fetal_Hemoglobin', 'Sweat_Chloride', 'Sickled_RBC_Percent', 'Disease']
df_clean = df[selected_columns].copy()
df_clean = df_clean[(df_clean['Fetal_Hemoglobin'] >= 0) & (df_clean['Sickled_RBC_Percent'] >= 0)]

# 3. الحل الجذري: تحويل الأرقام لأسماء بناءً على فك الشفرة الذي قمنا به
# هذا سيجعل الموديل يحفظ الأسماء بدلاً من الأرقام
correction_map = {
    0: "Thalassemia",
    1: "High Risk",
    2: "Normal",
    3: "Sickle Cell Anemia",
    4: "Cystic Fibrosis"
}
df_clean['Disease'] = df_clean['Disease'].map(correction_map)

print(" تم تجهيز البيانات وتحويل الأرقام إلى مسميات طبية.")
display(df_clean.head())

# 1. تقسيم البيانات
X = df_clean.drop('Disease', axis=1)
y = df_clean['Disease']

# 2. موازنة الفئات (SMOTE) لرفع الدقة
smote = SMOTE(random_state=42)
X_resampled, y_resampled = smote.fit_resample(X, y)

# 3. التقسيم لتدريب واختبار
X_train, X_test, y_train, y_test = train_test_split(X_resampled, y_resampled, test_size=0.2, random_state=42)

# 4. البحث عن أفضل إعدادات
param_grid = {
    'n_estimators': [100, 200],
    'max_depth': [10, 20, None],
    'min_samples_split': [2, 5]
}

print(" جاري تدريب الموديل المطور بالأسماء...")
rf = RandomForestClassifier(random_state=42)
grid_search = GridSearchCV(estimator=rf, param_grid=param_grid, cv=3, n_jobs=-1)
grid_search.fit(X_train, y_train)

final_model = grid_search.best_estimator_

# 5. التقييم
y_pred = final_model.predict(X_test)
print(f"الدقة النهائية: {accuracy_score(y_test, y_pred) * 100:.2f}%")
print("\n--- تقرير الأداء بالأسماء ---")
print(classification_report(y_test, y_pred))

# 6. حفظ الموديل
joblib.dump(final_model, 'thaqafni_model.pkl')
print("\n💾 تم حفظ الموديل: thaqafni_model.pkl")

def verify_model():
    # حالات اختبار نموذجية (سليم، ثلاسيميا، منجلي، تليف كيسي)
    test_cases = {
        "الحالة الطبيعية": [30, 0, 14.0, 1.0, 30.0, 0.5],
        "الثلاسيميا": [25, 1, 8.0, 20.0, 30.0, 2.0],
        "الأنيميا المنجلية": [20, 1, 9.0, 5.0, 30.0, 35.0],
        "التليف الكيسي": [15, 1, 12.0, 1.0, 85.0, 0.0]
    }

    columns = ['Age', 'Family_History', 'Hemoglobin', 'Fetal_Hemoglobin', 'Sweat_Chloride', 'Sickled_RBC_Percent']

    print("🔬 اختبار تشخيص الحالات بالأسماء:\n")
    for name, values in test_cases.items():
        data = pd.DataFrame([values], columns=columns)
        prediction = final_model.predict(data)[0]
        confidence = np.max(final_model.predict_proba(data)) * 100
        print(f"👈 {name} -> التوقع: {prediction} ({confidence:.2f}%)")

verify_model()