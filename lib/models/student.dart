class Student {
  String? id;
  String name;
  int age;
  String department;

  Student({
    this.id,
    required this.name,
    required this.age,
    required this.department,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['_id'],
      name: json['name'],
      age: json['age'],
      department: json['department'],
    );
  }

  Map<String, dynamic> toJson() {
    return {"name": name, "age": age, "department": department};
  }
}
