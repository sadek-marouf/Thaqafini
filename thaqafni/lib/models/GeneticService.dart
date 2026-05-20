import 'dart:convert';
import 'package:http/http.dart' as http;

class GeneticService {
  // استبدلي هذا الرابط برابط الـ URL الخاص بكِ على Railway
  final String baseUrl = "https://your-railway-url.railway.app";

  Future<Map<String, dynamic>> predictGeneticRisk({
    required int age,
    required int familyHistory,       // سيُرسل كـ 0 أو 1
    required double hemoglobin,
    required double fetalHemoglobin,
    required double sweatChloride,
    required double sickledRbcPercent,
  }) async {
    final url = Uri.parse('$baseUrl/predict_genetic');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "age": age,
          "family_history": familyHistory,
          "hemoglobin": hemoglobin,
          "fetal_hemoglobin": fetalHemoglobin,
          "sweat_chloride": sweatChloride,
          "sickled_rbc_percent": sickledRbcPercent,
        }),
      );

      if (response.statusCode == 200) {
        // سيعيد الآن: diagnosis, diagnosis_ar, confidence
        return jsonDecode(response.body);
      } else {
        throw Exception("Failed to get prediction: ${response.statusCode}");
      }
    } catch (e) {
      return {"error": e.toString()};
    }
  }
}