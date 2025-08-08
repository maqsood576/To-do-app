class TaskModel {
  final String id;
  final String title;
  final bool isDone;
  final DateTime? dueDate;
  final DateTime? createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.isDone,
    this.dueDate,
    this.createdAt,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    bool? isDone,
    DateTime? dueDate,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isDone': isDone,
    'dueDate': dueDate?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
  };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['id'],
    title: json['title'],
    isDone: json['isDone'],
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
  );
}
