import 'package:dio/dio.dart';
import '../models/student.dart';

class ApiService {
  final Dio dio = Dio();

  final String baseUrl =
      "https://crudcrud.com/api/ad36a37e55aa4e02ac37a92f54b154b1/students";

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
      Response response = await dio.patch(
        "$baseUrl/$id",
        data: {"department": department},
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      print("PATCH SUCCESS");
      print(response.statusCode);
      print(response.data);
    } on DioException catch (e) {
      print("PATCH ERROR");
      print(e.response?.statusCode);
      print(e.response?.data);
    }
  }
  /*Future<void> patchStudent(String id, String department) async {
    await dio.patch("$baseUrl/$id", data: {"department": department});
  }*/

  Future<void> deleteStudent(String id) async {
    await dio.delete("$baseUrl/$id");
  }
}
