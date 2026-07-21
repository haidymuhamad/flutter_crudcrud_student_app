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

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();

  List<Student> students = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final data = await apiService.getStudents();

      if (!mounted) return;

      setState(() {
        students = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> addStudent() async {
    if (nameController.text.isEmpty ||
        ageController.text.isEmpty ||
        departmentController.text.isEmpty) {
      return;
    }

    Student student = Student(
      name: nameController.text,
      age: int.parse(ageController.text),
      department: departmentController.text,
    );

    await apiService.addStudent(student);

    nameController.clear();
    ageController.clear();
    departmentController.clear();

    fetchStudents();
  }

  void showUpdateDialog(Student student) {
    TextEditingController name = TextEditingController(text: student.name);
    TextEditingController age = TextEditingController(
      text: student.age.toString(),
    );
    TextEditingController department = TextEditingController(
      text: student.department,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Update Student"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: age,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Age"),
              ),
              TextField(
                controller: department,
                decoration: const InputDecoration(labelText: "Department"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Update"),
            onPressed: () async {
              Student updated = Student(
                id: student.id,
                name: name.text,
                age: int.parse(age.text),
                department: department.text,
              );

              await apiService.updateStudent(updated);

              Navigator.pop(context);
              fetchStudents();
            },
          ),
        ],
      ),
    );
  }

  void showPatchDialog(Student student) {
    TextEditingController department = TextEditingController(
      text: student.department,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Patch Department"),
        content: TextField(
          controller: department,
          decoration: const InputDecoration(labelText: "Department"),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Patch"),
            onPressed: () async {
              await apiService.patchStudent(
                student.id!,
                department.text.trim(),
              );

              Navigator.pop(context);

              await fetchStudents();
            },
          ),
        ],
      ),
    );
  }

  Future<void> deleteStudent(String id) async {
    await apiService.deleteStudent(id);
    fetchStudents();
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    departmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("CRUD"), centerTitle: true),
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

            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addStudent,
                child: const Text("Add Student"),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : students.isEmpty
                  ? const Center(child: Text("No Students"))
                  : RefreshIndicator(
                      onRefresh: fetchStudents,
                      child: ListView.builder(
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          Student student = students[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              title: Text(student.name),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Age: ${student.age}"),
                                  Text("Department: ${student.department}"),
                                  Text("ID: ${student.id}"),
                                ],
                              ),
                              trailing: SizedBox(
                                width: 120,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      tooltip: "PUT",
                                      onPressed: () =>
                                          showUpdateDialog(student),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.update,
                                        color: Colors.orange,
                                      ),
                                      tooltip: "PATCH",
                                      onPressed: () => showPatchDialog(student),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      tooltip: "DELETE",
                                      onPressed: () =>
                                          deleteStudent(student.id!),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
