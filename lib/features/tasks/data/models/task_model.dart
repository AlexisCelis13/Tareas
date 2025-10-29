import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
class TaskModel with _$TaskModel {
  const factory TaskModel({
    int? id,
    String? title,
    @JsonKey(name: 'body') String? description, // Mapped 'body' to 'description' and made nullable
    @Default(false) bool completed,
  }) = _TaskModel;
  
  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);
}