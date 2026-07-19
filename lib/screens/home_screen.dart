import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();

  List<Student> students = [];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    students = await apiService.getStudents();

    for (var s in students) {
      print("Student name: ${s.name}");
      print("Student id: ${s.id}");
    }

    setState(() {});
  }

  Future<void> showUpdateDialog(Student student) async {
    final TextEditingController updateNameController = TextEditingController(
      text: student.name,
    );

    final TextEditingController updateAgeController = TextEditingController(
      text: student.age.toString(),
    );

    final TextEditingController updateDepartmentController =
        TextEditingController(text: student.department);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Update Student"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: updateNameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: updateAgeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Age"),
                ),
                TextField(
                  controller: updateDepartmentController,
                  decoration: const InputDecoration(labelText: "Department"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                Student updatedStudent = Student(
                  id: student.id,
                  name: updateNameController.text,
                  age: int.parse(updateAgeController.text),
                  department: updateDepartmentController.text,
                );

                await apiService.updateStudent(updatedStudent);

                await loadStudents();

                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<void> addStudent() async {
    try {
      Student student = Student(
        name: nameController.text,
        age: int.parse(ageController.text),
        department: departmentController.text,
      );

      await apiService.addStudent(student);

      await loadStudents();

      nameController.clear();
      ageController.clear();
      departmentController.clear();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Student Added")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> showPatchDialog(Student student) async {
    final TextEditingController departmentController = TextEditingController(
      text: student.department,
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Update Department"),
          content: TextField(
            controller: departmentController,
            decoration: const InputDecoration(labelText: "Department"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  print("1. Save button pressed");
                  print("PATCH ID: ${student.id}");

                  await apiService.patchStudent(
                    student.id!,
                    departmentController.text,
                  );

                  print("2. PATCH finished");

                  Navigator.pop(context);

                  print("3. Dialog closed");

                  await loadStudents();

                  print("4. Students loaded");
                } catch (e) {
                  print("PATCH ERROR: $e");

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Error: $e")));
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteStudent(Student student) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Student"),
        content: Text("Are you sure you want to delete ${student.name}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await apiService.deleteStudent(student.id!);

      await loadStudents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student CRUD"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Age",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: departmentController,
              decoration: const InputDecoration(
                labelText: "Department",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addStudent,
                child: const Text("Add Student"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: students.length,
                itemBuilder: (context, index) {
                  Student student = students[index];

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text("Age: ${student.age}"),

                          Text("Department: ${student.department}"),

                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                tooltip: "PUT",
                                onPressed: () {
                                  showUpdateDialog(student);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.update),
                                tooltip: "PATCH",
                                onPressed: () {
                                  showPatchDialog(student);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.delete),
                                tooltip: "DELETE",
                                onPressed: () {
                                  deleteStudent(student);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
