import 'package:dio/dio.dart';
import '../models/student.dart';

class ApiService {
  final Dio dio = Dio(
    BaseOptions(headers: {"Content-Type": "application/json"}),
  );

  final String baseUrl =
      "https://crudcrud.com/api/16ecb1810b264c718c616e83a2e015c9/students";

  Future<void> addStudent(Student student) async {
    await dio.post(baseUrl, data: student.toJson());
  }

  Future<List<Student>> getStudents() async {
    Response response = await dio.get(baseUrl);

    List data = response.data;

    return data.map((student) => Student.fromJson(student)).toList();
  }

  Future<void> updateStudent(Student student) async {
    await dio.put("$baseUrl/${student.id}", data: student.toJson());
  }

  Future<void> patchStudent(String id, String department) async {
    try {
      print("PATCH URL:");
      print("$baseUrl/$id");

      print("PATCH DATA:");
      print({"department": department});

      Response response = await dio.patch(
        "$baseUrl/$id",
        data: {"department": department},
      );

      print("SUCCESS");
      print(response.statusCode);
    } on DioException catch (e) {
      print("ERROR TYPE: ${e.type}");
      print("ERROR MESSAGE: ${e.message}");
      print("Status Code: ${e.response?.statusCode}");
      print("Response: ${e.response?.data}");

      rethrow;
    }
  }

  Future<void> deleteStudent(String id) async {
    await dio.delete("$baseUrl/$id");
  }
}
