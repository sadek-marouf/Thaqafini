import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FoodDataSeeder {
  static Future<void> seedFirst20Foods() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final CollectionReference nutritionRef = firestore.collection('Nutrition');


    final List<Map<String, dynamic>> foodItems = [
      {
        "id": "apple_pie",
        "title_ar": "فطيرة تفاح",
        "calories": 237,
        "protein": "2g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "تحتوي على سكريات عالية، يفضل تناول قطعة صغيرة وممارسة المشي."
      },
      {
        "id": "baby_back_ribs",
        "title_ar": "أضلاع لحم",
        "calories": 361,
        "protein": "25g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "غنية بالبروتين لكنها عالية الأملاح، احذري إذا كان ضغطك مرتفعاً."
      },
      {
        "id": "baklava",
        "title_ar": "بقلاوة",
        "calories": 334,
        "protein": "5g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "سكريات مركزة جداً، يفضل تجنبها في حالات سكر الحمل."
      },
      {
        "id": "beet_salad",
        "title_ar": "سلطة شمندر",
        "calories": 120,
        "protein": "2g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "خيار ممتاز وغني بالفيتامينات، مناسبة لجميع الحالات."
      },
      {
        "id": "breakfast_burrito",
        "title_ar": "بوريتو الإفطار",
        "calories": 300,
        "protein": "15g",
        "sugar_level": "medium",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "وجبة مشبعة، لكن انتبهي لكمية الكربوهيدرات."
      },
      {
        "id": "bruschetta",
        "title_ar": "بروسكيتا",
        "calories": 150,
        "protein": "4g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "مقبلات خفيفة وصحية."
      },
      {
        "id": "caesar_salad",
        "title_ar": "سلطة سيزر",
        "calories": 200,
        "protein": "10g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "غنية بالبروتين والألياف، جيدة للحمل الطبيعي."
      },
      {
        "id": "carrot_cake",
        "title_ar": "كيك جزر",
        "calories": 320,
        "protein": "4g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "رغم وجود الجزر، إلا أن السكر والدهون عالية."
      },
      {
        "id": "cheesecake",
        "title_ar": "تشيز كيك",
        "calories": 400,
        "protein": "6g",
        "sugar_level": "high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "دسمة جداً وعالية السكر، ينصح بالاعتدال التام."
      },
      {
        "id": "chicken_curry",
        "title_ar": "كاري دجاج",
        "calories": 243,
        "protein": "22g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "وجبة مغذية تساعد في بناء أنسجة الجنين."
      },
      {
        "id": "chocolate_cake",
        "title_ar": "كيك شوكولاتة",
        "calories": 370,
        "protein": "5g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "تجنبيها إذا كنتِ تعانين من سكر الحمل."
      },
      {
        "id": "club_sandwich",
        "title_ar": "كلوب ساندوتش",
        "calories": 320,
        "protein": "18g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "انتبهي للملح في الأجبان واللحوم الباردة."
      },
      {
        "id": "cup_cakes",
        "title_ar": "كب كيك",
        "calories": 250,
        "protein": "3g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "سكريات سريعة، تفضل ممارسة المشي بعدها."
      },
      {
        "id": "donuts",
        "title_ar": "دونات",
        "calories": 300,
        "protein": "4g",
        "sugar_level": "high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "مقليات وعالية السكر، لا تناسب الحالات عالية الخطورة."
      },
      {
        "id": "dumplings",
        "title_ar": "دمبلينغ (فطائر صينية)",
        "calories": 180,
        "protein": "8g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "خيار خفيف إذا كانت مطهوة على البخار."
      },
      {
        "id": "edamame",
        "title_ar": "إيدامامي",
        "calories": 120,
        "protein": "11g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "سناك رائع جداً للحوامل وغني بالبروتين النباتي."
      },
      {
        "id": "eggs_benedict",
        "title_ar": "بيض بينديكت",
        "calories": 350,
        "protein": "16g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "تجنبي الصلصات الدسمة إذا كان ضغطك مرتفعاً."
      },
      {
        "id": "falafel",
        "title_ar": "فلافل",
        "calories": 330,
        "protein": "13g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "مفيدة ولكن يفضل عدم الإكثار من المقليات."
      },
      {
        "id": "french_fries",
        "title_ar": "بطاطس مقلية",
        "calories": 312,
        "protein": "3g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "عالية الأملاح والدهون المتحولة، قللي منها قدر الإمكان."
      },
      {
        "id": "greek_salad",
        "title_ar": "سلطة يونانية",
        "calories": 150,
        "protein": "4g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "مثالية للحوامل، غنية بالألياف والدهون الصحية."
      },
      {
        "id": "chicken_wings",
        "title_ar": "أجنحة دجاج",
        "calories": 290,
        "protein": "18g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "عالية الصوديوم والدهون، قد تسبب احتباس السوائل وزيادة الضغط."
      },
      {
        "id": "chocolate_mousse",
        "title_ar": "موس الشوكولاتة",
        "calories": 225,
        "protein": "4g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "حلى غني بالسكر، تجنبيه في حال وجود سكر حمل."
      },
      {
        "id": "churros",
        "title_ar": "شوروز",
        "calories": 116,
        "protein": "1g",
        "sugar_level": "high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "عجين مقلي بالسكر، سعرات حرارية فارغة لا تخدم نمو الجنين."
      },
      {
        "id": "clam_chowder",
        "title_ar": "حساء المحار",
        "calories": 200,
        "protein": "12g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "غني بالمعادن لكنه مالح جداً، اشربي الكثير من الماء بعده."
      },
      {
        "id": "club_sandwich",
        "title_ar": "كلوب ساندوتش",
        "calories": 320,
        "protein": "15g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "يحتوي على لحوم باردة؛ تأكدي من جودتها ومصدرها لتجنب البكتيريا."
      },
      {
        "id": "crab_cakes",
        "title_ar": "كعك السلطعون",
        "calories": 160,
        "protein": "12g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "مصدر جيد للبروتين البحري، يفضل أن يكون مشوياً وليس مقلياً."
      },
      {
        "id": "creme_brulee",
        "title_ar": "كريم بروليه",
        "calories": 350,
        "protein": "4g",
        "sugar_level": "very_high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "يحتوي على كمية كبيرة من السكر المكرر والدهون المشبعة."
      },
      {
        "id": "croque_madame",
        "title_ar": "كروك مدام",
        "calories": 450,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "وجبة دسمة جداً وعالية السعرات، لا تناسب الحوامل ذوات الوزن الزائد."
      },
      {
        "id": "cup_cakes",
        "title_ar": "كب كيك",
        "calories": 305,
        "protein": "3g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "سكريات سريعة ترفع الأنسولين بشكل حاد، يفضل تناول البدائل الصحية."
      },
      {
        "id": "deviled_eggs",
        "title_ar": "بيض محشو",
        "calories": 65,
        "protein": "6g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "البيض مصدر رائع لمادة الكولين المهمة لنمو دماغ الجنين."
      },
      {
        "id": "donuts",
        "title_ar": "دونات",
        "calories": 452,
        "protein": "5g",
        "sugar_level": "very_high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "مزيج من السكر والدهون المقلية، يفضل تجنبها تماماً."
      },
      {
        "id": "dumplings",
        "title_ar": "دمبلينغ (فطائر)",
        "calories": 40,
        "protein": "2g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "انتبهي لصلصة الصويا المرافقة لأنها عالية الصوديوم جداً."
      },
      {
        "id": "edamame",
        "title_ar": "إيدامامي",
        "calories": 122,
        "protein": "11g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "أفضل وجبة خفيفة للحامل؛ بروتين وألياف وفوليك أسيد طبيعي."
      },
      {
        "id": "eggs_benedict",
        "title_ar": "بيض بينديكت",
        "calories": 350,
        "protein": "15g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "تأكدي من طهي البيض جيداً وتجنبي الصلصة إذا كان ضغطك مرتفعاً."
      },
      {
        "id": "escargots",
        "title_ar": "حلزون",
        "calories": 90,
        "protein": "16g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "مصدر غير معتاد للبروتين، لكنه صحي إذا طُهي جيداً وبدون زبدة زائدة."
      },
      {
        "id": "falafel",
        "title_ar": "فلافل",
        "calories": 333,
        "protein": "13g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "بروتين نباتي ممتاز، يفضل تناولها مع الكثير من السلطة."
      },
      {
        "id": "filet_mignon",
        "title_ar": "فيليه مينيون (ستيك)",
        "calories": 267,
        "protein": "26g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "مصدر ممتاز للحديد. يجب طهيه جيداً (Well done) لحماية الجنين."
      },
      {
        "id": "fish_and_chips",
        "title_ar": "سمك وبطاطس مقلية",
        "calories": 500,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "وجبة دسمة ومقلية، تزيد من أعراض الحموضة والارتجاع."
      },
      {
        "id": "foie_gras",
        "title_ar": "فوا جرا (كبد الإوز)",
        "calories": 462,
        "protein": "11g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "تحذير: تحتوي على نسبة عالية جداً من فيتامين A الذي قد يضر الجنين بجرعات كبيرة."
      },
      {
        "id": "french_fries",
        "title_ar": "بطاطس مقلية",
        "calories": 312,
        "protein": "3g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "أملاح عالية ودهون مشبعة، لا ينصح بها في حالات ضغط الحمل."
      },
      {
        "id": "french_onion_soup",
        "title_ar": "حساء البصل الفرنسي",
        "calories": 250,
        "protein": "10g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "غني بالبوتاسيوم ولكن الصوديوم مرتفع بسبب الجبن والخبز، احذري إذا كان ضغطك مرتفعاً."
      },
      {
        "id": "french_toast",
        "title_ar": "فرنش توست",
        "calories": 230,
        "protein": "8g",
        "sugar_level": "high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "وجبة غنية بالكربوهيدرات والسكريات، يفضل استخدام خبز القمح الكامل لتقليل سرعة امتصاص السكر."
      },
      {
        "id": "fried_calamari",
        "title_ar": "كاليماري مقلي",
        "calories": 175,
        "protein": "15g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "المقليات قد تزيد من الشعور بالغثيان والحرقة، يفضل استبدالها بالمشويات."
      },
      {
        "id": "fried_rice",
        "title_ar": "أرز مقلي",
        "calories": 163,
        "protein": "4g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "يحتوي على زيوت وأملاح عالية، حاولي تناوله مع الكثير من الخضروات الورقية."
      },
      {
        "id": "frozen_yogurt",
        "title_ar": "زبادي مثلج",
        "calories": 150,
        "protein": "5g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "بديل جيد للأيس كريم، لكن انتبهي للإضافات السكرية."
      },
      {
        "id": "garlic_bread",
        "title_ar": "خبز بالثوم",
        "calories": 350,
        "protein": "8g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Posture",
        "medical_advice": "الثوم مفيد للمناعة، لكن الزبدة والخبز الأبيض يرفعان السعرات والأملاح."
      },
      {
        "id": "gnocchi",
        "title_ar": "نيوكي (باستا بطاطس)",
        "calories": 130,
        "protein": "4g",
        "sugar_level": "medium",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "كربوهيدرات كثيفة، يفضل ممارسة المشي بعد تناولها بمدة قصيرة."
      },
      {
        "id": "greek_salad",
        "title_ar": "سلطة يونانية",
        "calories": 150,
        "protein": "6g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "تحتوي على ألياف ومعادن مهمة، الجبن الفيتا يزودك بالكالسيوم اللازم لعظام الجنين."
      },
      {
        "id": "grilled_cheese_sandwich",
        "title_ar": "ساندوتش جبن مشوي",
        "calories": 378,
        "protein": "14g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "عالي الصوديوم والدهون، احذري من زيادة الوزن المفاجئة."
      },
      {
        "id": "grilled_salmon",
        "title_ar": "سلمون مشوي",
        "calories": 208,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "مصدر ممتاز للأوميغا 3 والبروتين، رائع لتطور دماغ الجنين."
      },
      {
        "id": "guacamole",
        "title_ar": "غواكامولي (أفوكادو)",
        "calories": 160,
        "protein": "2g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "دهون صحية (أوميغا 9) وحمض الفوليك، خيار ذكي جداً للحوامل."
      },
      {
        "id": "gyoza",
        "title_ar": "غيوزا (فطائر يابانية)",
        "calories": 30,
        "protein": "2g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "تحتوي على صوديوم عالٍ؛ تجنبي صلصة الصويا الزائدة."
      },
      {
        "id": "hamburger",
        "title_ar": "هامبرغر",
        "calories": 295,
        "protein": "17g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "وجبة سريعة دسمة؛ تأكدي من نضج اللحم تماماً (Well Done) لتفادي البكتيريا."
      },
      {
        "id": "hot_and_sour_soup",
        "title_ar": "حساء حامض حلو",
        "calories": 100,
        "protein": "6g",
        "sugar_level": "medium",
        "salt_level": "very_high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "الصوديوم فيها مرتفع جداً، لا تناسب الحوامل اللاتي يعانين من تورم الأطراف."
      },
      {
        "id": "hot_dog",
        "title_ar": "هوت دوغ",
        "calories": 150,
        "protein": "5g",
        "sugar_level": "low",
        "salt_level": "very_high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "لحوم مصنعة؛ يفضل تجنبها خلال الحمل لقلة قيمتها الغذائية واحتمال احتوائها على مواد حافظة ضارة."
      },
      {
        "id": "huevos_rancheros",
        "title_ar": "هويفوس رانشيروس (بيض مكسيكي)",
        "calories": 450,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "بروتين ممتاز وطاقة عالية لبداية يومك."
      },
      {
        "id": "hummus",
        "title_ar": "حمص",
        "calories": 166,
        "protein": "8g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "غني بحمض الفوليك والبروتين النباتي، رائع مع الخضروات الطازجة."
      },
      {
        "id": "ice_cream",
        "title_ar": "آيس كريم",
        "calories": 207,
        "protein": "3g",
        "sugar_level": "very_high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "سكريات عالية تسبب خمولاً لاحقاً، استبدليها بزبادي الفواكه الطبيعي."
      },
      {
        "id": "lasagna",
        "title_ar": "لازانيا",
        "calories": 135,
        "protein": "10g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "وجبة دسمة قد تسبب عسر هضم، تناولي حصة صغيرة فقط."
      },
      {
        "id": "lobster_bisque",
        "title_ar": "حساء جراد البحر (لوبستر)",
        "calories": 250,
        "protein": "12g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "يحتوي على كريمة وأملاح عالية، غني بالفسفور المهم."
      },
      {
        "id": "lobster_roll_sandwich",
        "title_ar": "ساندوتش جراد البحر",
        "calories": 400,
        "protein": "18g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "مصدر ممتاز للبروتين، لكن المايونيز والخبز يرفعان السعرات. تأكدي من طهيه جيداً."
      },
      {
        "id": "macaroni_and_cheese",
        "title_ar": "معكرونة بالجبن",
        "calories": 310,
        "protein": "11g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "وجبة عالية الكربوهيدرات والدهون المشبعة، قد تسبب زيادة سريعة في الوزن."
      },
      {
        "id": "macarons",
        "title_ar": "ماكرون",
        "calories": 100,
        "protein": "2g",
        "sugar_level": "very_high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "تحتوي على أصباغ وسكريات عالية، اكتفي بحبة واحدة فقط لتجنب ارتفاع السكر."
      },
      {
        "id": "miso_soup",
        "title_ar": "حساء ميسو",
        "calories": 40,
        "protein": "3g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "مفيد للهضم والبكتيريا النافعة، لكنه مالح جداً؛ لا يناسب الحوامل اللاتي يعانين من ضغط الدم."
      },
      {
        "id": "mussels",
        "title_ar": "بلح البحر (المحار)",
        "calories": 172,
        "protein": "24g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "غني جداً بالحديد وفيتامين B12. يجب التأكد من طهيه تماماً (مفتوح) لتجنب التسمم الغذائي."
      },
      {
        "id": "nachos",
        "title_ar": "ناتشوز",
        "calories": 306,
        "protein": "5g",
        "sugar_level": "low",
        "salt_level": "very_high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "أملاح ودهون مفرطة، تسبب احتباس السوائل وتورم القدمين (Edema)."
      },
      {
        "id": "omelette",
        "title_ar": "أومليت",
        "calories": 154,
        "protein": "13g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "من أفضل الوجبات الصباحية، الكولين في البيض أساسي لتطور الجهاز العصبي للجنين."
      },
      {
        "id": "onion_rings",
        "title_ar": "حلقات بصل مقلية",
        "calories": 411,
        "protein": "4g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "مقليات ثقيلة قد تسبب حرقة معدة شديدة (Heartburn) في الشهور الأخيرة."
      },
      {
        "id": "oysters",
        "title_ar": "محار",
        "calories": 199,
        "protein": "9g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "غني بالزنك، لكن يمنع منعاً باتاً تناوله نيئاً خلال الحمل لتفادي بكتيريا الليستيريا."
      },
      {
        "id": "pad_thai",
        "title_ar": "باد تاي (نودلز تايلاندي)",
        "calories": 357,
        "protein": "15g",
        "sugar_level": "high",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "مزيج من السكر والملح، يفضل تناوله بحذر وممارسة المشي بعده."
      },
      {
        "id": "paella",
        "title_ar": "باييلا (أرز إسباني)",
        "calories": 156,
        "protein": "12g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "وجبة متكاملة، تأكدي من نضج جميع المأكولات البحرية بداخلها."
      },
      {
        "id": "pancakes",
        "title_ar": "بان كيك",
        "calories": 227,
        "protein": "6g",
        "sugar_level": "high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "ترفع سكر الدم بسرعة، يفضل استخدام العسل الطبيعي بدلاً من الشراب الصناعي."
      },
      {
        "id": "panna_cotta",
        "title_ar": "بانا كوتا",
        "calories": 250,
        "protein": "4g",
        "sugar_level": "very_high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "حلوى دسمة، تجنبيها في حالات السمنة المفرطة أثناء الحمل."
      },
      {
        "id": "peking_duck",
        "title_ar": "بط بكين",
        "calories": 337,
        "protein": "19g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "لحم البط دسم جداً، انزعي الجلد لتقليل الدهون المشبعة."
      },
      {
        "id": "pho",
        "title_ar": "فو (حساء فيتنامي)",
        "calories": 350,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "very_high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "الحساء صحي لكن الصوديوم مرتفع جداً؛ اطلبي تقليل الملح في المرق."
      },
      {
        "id": "pizza",
        "title_ar": "بيتزا",
        "calories": 266,
        "protein": "11g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "تحتوي على أملاح وكربوهيدرات عالية، يفضل اختيار بيتزا الخضروات."
      },
      {
        "id": "pork_chop",
        "title_ar": "شرائح لحم (بديل: ضأن/عجل)",
        "calories": 242,
        "protein": "27g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "اللحوم الحمراء ترفع مستويات الحديد المخزنة (Ferritin) للوقاية من الأنيميا."
      },
      {
        "id": "poutine",
        "title_ar": "بوتين (بطاطس بمرق وجبن)",
        "calories": 510,
        "protein": "15g",
        "sugar_level": "low",
        "salt_level": "very_high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "وجبة ثقيلة جداً بالأملاح والدهون، قد تسبب خمولاً وارتفاعاً في الضغط."
      },
      {
        "id": "prime_rib",
        "title_ar": "برايم ريب (لحم مشوي)",
        "calories": 400,
        "protein": "21g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "تأكدي من طهيه جيداً (Medium Well أو Well Done) لضمان السلامة الصحية."
      },
      {
        "id": "pulled_pork_sandwich",
        "title_ar": "ساندوتش لحم مسحب (بديل: دجاج)",
        "calories": 350,
        "protein": "25g",
        "sugar_level": "high",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "صلصة الباربيكيو تحتوي على سكر مرتفع جداً، انتبهي للكمية."
      },
      {
        "id": "ramen",
        "title_ar": "رامن",
        "calories": 436,
        "protein": "11g",
        "sugar_level": "low",
        "salt_level": "very_high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "الصوديوم في مرق الرامن مرتفع جداً؛ قد يؤدي لارتفاع الضغط المفاجئ."
      },
      {
        "id": "ravioli",
        "title_ar": "رافيولي",
        "calories": 200,
        "protein": "8g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "عجين محشو بالجبن، لذيذ ولكن كربوهيدراته عالية؛ تناوليها باعتدال."
      },
      {
        "id": "red_velvet_cake",
        "title_ar": "كيك ريد فيلفيت",
        "calories": 367,
        "protein": "4g",
        "sugar_level": "very_high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "سكريات وأصباغ صناعية، يفضل تجنبها في حالات سكر الحمل أو زيادة الوزن."
      },
      {
        "id": "risotto",
        "title_ar": "ريزوتو",
        "calories": 350,
        "protein": "7g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "نشويات كثيفة وقد تكون مالحة بسبب المرق والأجبان."
      },
      {
        "id": "samosa",
        "title_ar": "سمبوسة",
        "calories": 250,
        "protein": "5g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "المقليات تسبب ثقلاً في الهضم، يفضل طهيها في القلاية الهوائية."
      },
      {
        "id": "sashimi",
        "title_ar": "ساشيمي",
        "calories": 130,
        "protein": "25g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "تحذير: يمنع تناول الأسماك النيئة تماماً للحامل لتجنب الليستيريا؛ يرجى طهيه جيداً."
      },
      {
        "id": "scallops",
        "title_ar": "اسكالوب (محار صدفي)",
        "calories": 111,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Posture",
        "medical_advice": "مصدر غني بالبروتين والمعادن، رائع لنمو الجنين عند طهيه جيداً."
      },
      {
        "id": "seaweed_salad",
        "title_ar": "سلطة أعشاب بحرية",
        "calories": 70,
        "protein": "2g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Stretch",
        "medical_advice": "غنية باليود المهم للغدة الدرقية، لكن انتبهي لمستوى الصوديوم."
      },
      {
        "id": "shrimp_and_grits",
        "title_ar": "روبيان مع جريش",
        "calories": 450,
        "protein": "25g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "وجبة مغذية جداً بالحديد والبروتين، حاولي تقليل الزبدة المضافة."
      },
      {
        "id": "spaghetti_bolognese",
        "title_ar": "سباغيتي بولونيز",
        "calories": 300,
        "protein": "15g",
        "sugar_level": "medium",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "توازن جيد بين الكربوهيدرات والبروتين، يفضل استخدام باستا القمح الكامل."
      },
      {
        "id": "spaghetti_carbonara",
        "title_ar": "سباغيتي كاربونارا",
        "calories": 400,
        "protein": "18g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "صلصة دسمة وأملاح عالية؛ تأكدي من طهي البيض في الصلصة جيداً."
      },
      {
        "id": "spring_rolls",
        "title_ar": "سبرينغ رولز",
        "calories": 150,
        "protein": "4g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "تجنبي الإكثار منها بسبب القلي العميق الذي يسبب عسر الهضم."
      },
      {
        "id": "steak",
        "title_ar": "ستيك لحم",
        "calories": 271,
        "protein": "25g",
        "sugar_level": "low",
        "salt_level": "low",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Resistance",
        "medical_advice": "ممتاز لمكافحة أنيميا الحمل. يجب طهيه جيداً (Well Done) لسلامة الجنين."
      },
      {
        "id": "strawberry_shortcake",
        "title_ar": "كيك فراولة",
        "calories": 280,
        "protein": "4g",
        "sugar_level": "high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Walk",
        "medical_advice": "الفراولة مفيدة، لكن الكريمة والسكر يتطلبان ممارسة المشي بعدها."
      },
      {
        "id": "sushi",
        "title_ar": "سوشي",
        "calories": 300,
        "protein": "10g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "يجب أن يكون السوشي مطهواً (Maki)؛ يمنع السوشي النيئ تماماً للحامل."
      },
      {
        "id": "tacos",
        "title_ar": "تاكو",
        "calories": 226,
        "protein": "12g",
        "sugar_level": "low",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Walk",
        "medical_advice": "وجبة غنية بالبروتين، انتبهي لصلصات الفلفل الحارة التي تزيد الحموضة."
      },
      {
        "id": "takoyaki",
        "title_ar": "تاكوياكي (كرات الأخطبوط)",
        "calories": 70,
        "protein": "3g",
        "sugar_level": "medium",
        "salt_level": "high",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": false,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "عجينة مقلية بداخلها أخطبوط؛ تأكدي من نضجها تماماً من الداخل."
      },
      {
        "id": "tiramisu",
        "title_ar": "تيراميسو",
        "calories": 450,
        "protein": "6g",
        "sugar_level": "very_high",
        "salt_level": "low",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "يحتوي على الكافيين والسكر العالي؛ يفضل تناوله بكميات صغيرة جداً."
      },
      {
        "id": "tuna_tartare",
        "title_ar": "تارتار التونة",
        "calories": 150,
        "protein": "20g",
        "sugar_level": "low",
        "salt_level": "medium",
        "is_safe_for_diabetes": true,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Breathe",
        "medical_advice": "تجنبي التونة النيئة والأسماك عالية الزئبق خلال فترة الحمل."
      },
      {
        "id": "waffles",
        "title_ar": "وافل",
        "calories": 291,
        "protein": "6g",
        "sugar_level": "high",
        "salt_level": "medium",
        "is_safe_for_diabetes": false,
        "is_safe_for_hypertension": true,
        "suggested_exercise_type": "Cardio",
        "medical_advice": "يرفع سكر الدم بسرعة كبيرة؛ حاولي إضافة فواكه طازجة بدلاً من الشراب السكري."
      }
    ];

    // عملية الرفع
    for (var item in foodItems) {
      await nutritionRef.doc(item['id']).set(item);
    }

    print("تم الرفع");
  }
}
class DietaryPlans{
  static Future<void> uploadDietaryPlans() async {
      final CollectionReference plansRef = FirebaseFirestore.instance.collection('DietaryPlans');

    List<Map<String, dynamic>> plans = [
      {
        "plan_id": "trimester_1",
        "min_week": 1,
        "max_week": 12,
        "title_ar": "خطة الثلث الأول: مرحلة التأسيس",
        "daily_calories": 1800,
        "focus_nutrient": "حمض الفوليك (Folic Acid)",
        "medical_importance": "تركيز كامل على منع تشوهات الجهاز العصبي وتطوير المشيمة.",
        "recommended_foods": ["الخضروات الورقية", "البقوليات", "الحمضيات", "البيض"],
        "prohibited_foods": ["الأسماك عالية الزئبق", "اللحوم غير المطبوخة", "الكافيين المفرط"],
        "special_notes": {
          "diabetes_case": "تجنب السكريات البسيطة لتقليل خطر سكر الحمل المبكر.",
          "hypertension_case": "تقليل الملح لتجنب احتباس السوائل المبكر."
        },
        "daily_tips": ["تناولي وجبات صغيرة متكررة لتجنب الغثيان.", "اشربي 8 أكواب ماء."]
      },
      {
        "plan_id": "trimester_2",
        "min_week": 13,
        "max_week": 26,
        "title_ar": "خطة الثلث الثاني: مرحلة النمو السريع",
        "daily_calories": 2200,
        "focus_nutrient": "الحديد والكالسيوم",
        "medical_importance": "دعم زيادة حجم دم الأم وبناء الهيكل العظمي للجنين.",
        "recommended_foods": ["اللحوم الحمراء", "الألبان", "السبانخ", "المكسرات"],
        "prohibited_foods": ["الوجبات السريعة", "المشروبات الغازية", "الأطعمة المعلبة"],
        "special_notes": {
          "diabetes_case": "التركيز على الكربوهيدرات المعقدة لمنع قفزات السكر.",
          "hypertension_case": "تجنب المخللات والموالح تماماً."
        },
        "daily_tips": ["زيادة استهلاك الكالسيوم.", "المشي الخفيف بعد الوجبات."]
      },
      {
        "plan_id": "trimester_3",
        "min_week": 27,
        "max_week": 40,
        "title_ar": "خطة الثلث الثالث: مرحلة الاستعداد",
        "daily_calories": 2400,
        "focus_nutrient": "أوميغا 3 والبروتين",
        "medical_importance": "تطوير دماغ الجنين وزيادة وزنه الصحي قبل الولادة.",
        "recommended_foods": ["السلمون", "الجوز", "الدجاج", "الأفوكادو"],
        "prohibited_foods": ["الأطعمة الثقيلة", "الأملاح العالية"],
        "special_notes": {
          "diabetes_case": "مراقبة السكر بشكل مكثف مع الالتزام بالحصص.",
          "hypertension_case": "مراقبة الوزن بدقة لتجنب تسمم الحمل."
        },
        "daily_tips": ["الأطعمة سهلة الهضم لتقليل الحموضة.", "الاستعداد النفسي والبدني للولادة."]
      }
    ];

    for (var plan in plans) {
      // نستخدم plan_id كاسم للوثيقة (Document ID) لسهولة الوصول إليها
      await plansRef.doc(plan['plan_id']).set(plan);
    }
    print("✅ تم رفع جميع الخطط الغذائية بنجاح!");
  }
}


class ExerciseUploader {
  static Future<void> uploadSuggestedExercises() async {
    final CollectionReference exercises =
    FirebaseFirestore.instance.collection('Exercises');

    // قائمة التمارين المتوافقة مع مخطط الـ Class Diagram في التقرير
    final List<Map<String, dynamic>> exercisesList = [
      {
        "name_ar": "تنفس البطن العميق",
        "category": "Breathe", // كما ورد في التقرير
        "intensity": "Low",
        "intensity_ar": "منخفضة",
        "duration": 5,
        "suitable_trimester": [1, 2, 3],
        "benefits_ar": "تحسين مستويات الأكسجين وتقليل التوتر وضغط الدم.",
        "warning_ar": "توقفي فوراً في حال الشعور بدوار.",
        "image_url": "https://gymvisual.com/img/p/2/3/0/0/9/23009.gif",
        "video_url": "https://www.youtube.com/watch?v=exercise1",
      },
      {
        "name_ar": "إطالة القطة والكلب (Cat-Cow)",
        "category": "Stretch",
        "intensity": "Low",
        "intensity_ar": "منخفضة",
        "duration": 8,
        "suitable_trimester": [1, 2, 3],
        "benefits_ar": "تخفيف آلام أسفل الظهر وزيادة مرونة العمود الفقري.",
        "warning_ar": "حافظي على حركات بطيئة ولا تضغطي على البطن.",
        "image_url": "https://gymvisual.com/img/p/2/0/3/0/5/20305.gif",
        "video_url": "https://www.youtube.com/watch?v=exercise2",
      },
      {
        "name_ar": "تمرين الجسر (Pelvic Tilt)",
        "category": "Resistance",
        "intensity": "Medium",
        "intensity_ar": "متوسطة",
        "duration": 10,
        "suitable_trimester": [2, 3],
        "benefits_ar": "تقوية عضلات الحوض والظهر استعداداً للولادة.",
        "warning_ar": "لا تستلقي على ظهرك لفترات طويلة إذا شعرتِ بضيق تنفس.",
        "image_url": "https://gymvisual.com/img/p/1/0/3/4/5/10345.gif",
        "video_url": "https://www.youtube.com/watch?v=exercise3",
      },
      {
        "name_ar": "المشي السريع الهادئ",
        "category": "Cardio",
        "intensity": "Medium",
        "intensity_ar": "متوسطة",
        "duration": 15,
        "suitable_trimester": [1, 2],
        "benefits_ar": "تنشيط الدورة الدموية وحرق السكر الزائد بعد الوجبات.",
        "warning_ar": "ارتدي حذاءً مريحاً واشربي الكثير من الماء.",
        "image_url": "https://gymvisual.com/img/p/2/8/2/4/3/28243.gif",
        "video_url": "https://www.youtube.com/watch?v=exercise4",
      },
      {
        "name_ar": "إطالة الجانبين بوضعية الجلوس",
        "category": "Prolongation",
        "intensity": "Low",
        "intensity_ar": "منخفضة",
        "duration": 6,
        "suitable_trimester": [1, 2, 3],
        "benefits_ar": "توسيع القفص الصدري وتسهيل عملية التنفس مع كبر حجم الجنين.",
        "warning_ar": "تجنبي الحركات الفجائية.",
        "image_url": "https://gymvisual.com/img/p/2/1/5/4/1/21541.gif",
        "video_url": "https://www.youtube.com/watch?v=exercise5",
      }
    ];

    try {
      for (var exercise in exercisesList) {
        // نستخدم الـ name_ar كـ ID للوثيقة لتجنب التكرار
        await exercises.doc(exercise['name_ar']).set(exercise);
      }
      print("✅ تم رفع كافة التمارين بنجاح إلى Firestore!");
    } catch (e) {
      print("❌ خطأ أثناء الرفع: $e");
    }
  }
}


class message {static  Future<void> getMyDeviceToken() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // طلب إذن الإشعارات (مهم جداً للـ iOS والنسخ الحديثة من أندرويد)
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    // جلب التوكن
    String? token = await messaging.getToken();
    print("--------- My Device Token ---------");
    print(token);
    print("-----------------------------------");
  } else {
    print('المستخدم رفض إذن الإشعارات');
  }
}}
class advise {

   static Future<void> seedMotivationalAdvices() async {
  final firestore = FirebaseFirestore.instance;

  final advices = [

    "أنتِ أقوى مما تظنين 💛",
    "كل يوم يقربكِ أكثر من لقاء طفلك 👶",
    "اهتمي بنفسك… فأنتِ عالم كامل لطفلك",
    "استرخي، فالتوتر لا يساعدك ولا يساعد صغيرك",
    "جسمك يقوم بمعجزة حقيقية الآن ✨",
    "نامي جيداً… النوم غذاء للأم والجنين",
    "كل لحظة تعب ستتحول لفرح عند الولادة ❤️",
    "المشي الخفيف يومياً يصنع فرقاً كبيراً",
    "ابتسمي… فطفلك يشعر بمشاعرك",
    "أنتِ تقومين بأعظم مهمة في الحياة 🤰",
  ];

  for (final text in advices) {
    await firestore
        .collection("MotivationalAdvice")
        .add({'text': text});
  }

  print("تمت إضافة النصائح بنجاح");
}}



class PregnancyStagesData {
  static List<Map<String, dynamic>> stagesList = [
    {
      "week": 4,
      "title": "مرحلة الانغراس",
      "babySize": "بذرة سمسم",
      "description": "تتحول البويضة المخصبة إلى مضغة وتلتصق بجدار الرحم. يبدأ كيس السلوي والحبل السري بالتشكل.",
      "motherChanges": "قد تشعرين بأعراض تشبه أعراض الدورة الشهرية مع غيابها.",
      "tips": "ابدئي بتناول حمض الفوليك وتجنبي الأدوية دون استشارة طبية."
    },
    {
      "week": 8,
      "title": "بداية تشكل الأعضاء",
      "babySize": "حبة فاصولياء",
      "description": "يبدأ القلب بالنبض، وتظهر براعم الأطراف التي ستصبح يدين وقدمين. يبدأ تشكل الملامح الأولية للوجه.",
      "motherChanges": "الغثيان الصباحي وكثرة التبول هما السمة الغالبة في هذه الفترة.",
      "tips": "تناولي وجبات صغيرة متفرقة لتجنب الغثيان واشربي الكثير من السوائل."
    },
    {
      "week": 12,
      "title": "نهاية الثلث الأول",
      "babySize": "حبة ليمون",
      "description": "تكتمل معظم الأعضاء الحيوية وبداية تشكل الأظافر والأسنان تحت اللثة. يبدأ الجنين بالحركة البسيطة.",
      "motherChanges": "تتحسن مستويات الطاقة ويبدأ الغثيان بالانخفاض تدريجياً.",
      "tips": "استشيري طبيبك بشأن الفحوصات الجينية الروتينية لهذه المرحلة."
    },
    {
      "week": 16,
      "title": "تطور الجهاز العصبي",
      "babySize": "حبة إجاص",
      "description": "يستطيع الجنين الآن التحرك بشكل أكثر تناسقاً، وتبدأ الكلى بالعمل وإفراز البول في السائل المحيط به.",
      "motherChanges": "يبدأ بطنك بالبروز بشكل واضح وقد تشعرين ببعض الحركات الخفيفة (الرفرفة).",
      "tips": "احرصي على وضعيات جلوس مريحة لدعم الظهر."
    },
    {
      "week": 20,
      "title": "منتصف الحمل",
      "babySize": "حبة موز",
      "description": "يغطي جسم الجنين مادة بيضاء تحمي جلده. تتطور حواس السمع والتذوق لديه بشكل كبير.",
      "motherChanges": "تزداد الشهية للطعام، وقد تشعرين بحكة في جلد البطن نتيجة التمدد.",
      "tips": "حان وقت تصوير السونار التفصيلي (Anatomy Scan) للتأكد من سلامة الأعضاء."
    },
    {
      "week": 24,
      "title": "بداية الحيوية",
      "babySize": "حبة ذرة",
      "description": "تتشكل الرئتان وتبدأ القنوات التنفسية بالنمو. يستجيب الجنين للأصوات الخارجية واللمس.",
      "motherChanges": "قد تعانين من تورم خفيف في القدمين أو تشنجات في الساقين.",
      "tips": "ارفعي قدميك عند الجلوس وراقبي مستويات السكر في الدم."
    },
    {
      "week": 28,
      "title": "بداية الثلث الأخير",
      "babySize": "حبة باذنجان كبيرة",
      "description": "يستطيع الجنين فتح وإغلاق عينيه الآن. يبدأ الدماغ بالتحكم في درجة حرارة الجسم.",
      "motherChanges": "صعوبة في النوم وضيق بسيط في التنفس نتيجة ضغط الرحم على الحجاب الحاجز.",
      "tips": "ابدئي بالتحدث مع جنينك فهو يسمعك بوضوح الآن."
    },
    {
      "week": 32,
      "title": "زيادة الوزن السريعة",
      "babySize": "حبة قرع عسلي",
      "description": "يكتسب الجنين طبقة دهنية تحت الجلد تجعله يبدو ممتلئاً. تكتمل معظم الحواس.",
      "motherChanges": "تزداد حدة آلام الظهر وتصبح حركات الجنين أقوى وأحياناً مؤلمة.",
      "tips": "تناولي الأطعمة الغنية بالكالسيوم والحديد لدعم نمو عظام الجنين."
    },
    {
      "week": 36,
      "title": "الاستعداد للنزول",
      "babySize": "حبة بطيخ متوسطة",
      "description": "يتخذ الجنين وضعية الرأس للأسفل غالباً. تكتمل الرئتان بشكل كافٍ للتنفس خارج الرحم.",
      "motherChanges": "ينزل الجنين إلى الحوض، مما يخفف ضيق التنفس لكن يزيد الضغط على المثانة.",
      "tips": "حضري حقيبة الولادة وراجعي خطة الولادة مع طبيبك."
    },
    {
      "week": 40,
      "title": "موعد اللقاء",
      "babySize": "حبة يقطين كبيرة",
      "description": "الجنين مكتمل النمو تماماً وينتظر بدء المخاض. تنزل الأجسام المضادة من الأم للجنين لتقوية مناعته.",
      "motherChanges": "تزايد الانقباضات التحضيرية (براكستون هيكس) وشعور بالثقل الشديد.",
      "tips": "راقبي علامات الولادة (نزول الماء أو الانقباضات المنتظمة) وتوكلي على الله."
    }
  ];

  static Future<void> uploadPregnancyStages() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    WriteBatch batch = firestore.batch();

    for (var stage in stagesList) {
      DocumentReference docRef = firestore.collection('PregnancyInformation').doc('week_${stage['week']}');
      batch.set(docRef, stage);
    }

    try {
      await batch.commit();
      print("✅ تم رفع المحتوى الطبي لجميع الأسابيع بنجاح!");
    } catch (e) {
      print("❌ فشل الرفع: $e");
    }
  }
}