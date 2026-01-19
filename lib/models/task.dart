class Task {
  final String id;
  final String subject;
  final String title;
  final DateTime dueDate;
  bool isDone;

  Task({
    required this.id,
    required this.subject,
    required this.title,
    required this.dueDate,
    this.isDone = false,
  });

  // Factory constructor to create a Task from a map (useful for serialization)
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      subject: map['subject'],
      title: map['title'],
      dueDate: DateTime.parse(map['dueDate']),
      isDone: map['isDone'] ?? false,
    );
  }

  // Method to convert Task to a map (useful for serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'isDone': isDone,
    };
  }
}