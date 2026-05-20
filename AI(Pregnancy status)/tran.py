import pandas as pd

# قراءة ملف البيانات
df = pd.read_csv("Maternal Health Risk Data Set.csv")
Maternal Health Risk Data Set.csv
# عرض أبعاد البيانات (عدد الصفوف والأعمدة)
print("Shape:", df.shape)

# عرض أول 5 صفوف لفهم شكل البيانات
df.head()


# عرض معلومات عن أنواع البيانات
df.info()

# التأكد من عدم وجود قيم مفقودة
print("\nMissing Values:\n")
print(df.isnull().sum())

# عرض توزيع الفئات (Low / Mid / High)
print("\nClass Distribution:\n")
print(df['RiskLevel'].value_counts())


# تحويل الفئات النصية إلى أرقام
# low risk = 0, mid risk = 1, high risk = 2
df['RiskLevel'] = df['RiskLevel'].map({
    'low risk': 0,
    'mid risk': 1,
    'high risk': 2
})


# فصل الميزات (Features) عن الهدف (Target)
X = df.drop("RiskLevel", axis=1)  # جميع الأعمدة ما عدا الهدف
y = df["RiskLevel"]              # العمود الهدف

print("Features shape:", X.shape)
print("Target shape:", y.shape)


from sklearn.model_selection import train_test_split

# تقسيم البيانات إلى 80% تدريب و20% اختبار
# stratify=y للحفاظ على نفس توزيع الفئات
X_train, X_test, y_train, y_test = train_test_split(
    X, y,
    test_size=0.2,
    random_state=42,
    stratify=y
)

print("Training set:", X_train.shape)
print("Test set:", X_test.shape)


from sklearn.ensemble import RandomForestClassifier

# إنشاء نموذج Random Forest
rf_model = RandomForestClassifier(
    n_estimators=100,  # عدد الأشجار
    random_state=42    # لضمان نفس النتائج عند إعادة التشغيل
)

# تدريب النموذج على بيانات التدريب
rf_model.fit(X_train, y_train)


import joblib

joblib.dump(rf_model, "random_forest_model.joblib")


loaded_model = joblib.load("random_forest_model.joblib")

print("Test Accuracy after loading:",
      loaded_model.score(X_test, y_test))


from sklearn.metrics import accuracy_score, classification_report, confusion_matrix

# التنبؤ باستخدام بيانات الاختبار
y_pred = rf_model.predict(X_test)

# حساب الدقة
print("Accuracy:", accuracy_score(y_test, y_pred))

# عرض تقرير التصنيف (Precision, Recall, F1-score)
print("\nClassification Report:\n")
print(classification_report(y_test, y_pred))

# عرض مصفوفة الالتباس
print("\nConfusion Matrix:\n")
print(confusion_matrix(y_test, y_pred))


# حساب دقة التدريب
train_accuracy = rf_model.score(X_train, y_train)

# حساب دقة الاختبار
test_accuracy = rf_model.score(X_test, y_test)

print("Training Accuracy:", train_accuracy)
print("Test Accuracy:", test_accuracy)


from sklearn.model_selection import StratifiedKFold, cross_val_score
import numpy as np

# إنشاء 5 تقسيمات مختلفة للبيانات
skf = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)

# حساب الدقة عبر 5 اختبارات مختلفة
cv_scores = cross_val_score(rf_model, X, y, cv=skf)

print("Cross Validation Accuracies:", cv_scores)
print("Mean CV Accuracy:", np.mean(cv_scores))
print("Standard Deviation:", np.std(cv_scores))


# استخراج أهمية كل ميزة في اتخاذ القرار
feature_importances = pd.DataFrame({
    'Feature': X.columns,
    'Importance': rf_model.feature_importances_
}).sort_values(by='Importance', ascending=False)

feature_importances
