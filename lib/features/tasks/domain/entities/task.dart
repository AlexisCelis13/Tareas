import 'package:equatable/equatable.dart';

class Task extends Equatable {
  const Task({
    this.id,
    this.title, // Changed to nullable
    this.description, // Changed to nullable
    this.completed = false,
  });

  final int? id;
  final String? title; // Explicitly String?
  final String? description; // Explicitly String?
  final bool completed;

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      completed: json['completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'completed': completed,
    };
  }

  @override
  List<Object?> get props => [id, title, description, completed];
}