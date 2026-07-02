/// Data model representing a "Course" for the CRUD feature.
///
/// JSONPlaceholder (https://jsonplaceholder.typicode.com/guide) does not
/// expose a dedicated "courses" resource, so — as is the standard
/// approach when using this API for practice — the `/posts` resource is
/// reused and re-labelled for our domain:
///
///   JSONPlaceholder `Post` field  ->  Course field
///   ----------------------------------------------
///   id                            ->  id
///   userId                        ->  instructorId
///   title                         ->  title
///   body                          ->  description
///
/// This keeps the request/response shape identical to what the API
/// guide documents for GET/POST/PUT/DELETE on `/posts`, while still
/// presenting meaningful "course" data in the UI.
class Course {
  final int? id;
  final int instructorId;
  final String title;
  final String description;

  const Course({
    this.id,
    required this.instructorId,
    required this.title,
    required this.description,
  });

  /// Builds a [Course] from a JSONPlaceholder `/posts` JSON object.
  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int?,
      instructorId: (json['userId'] as int?) ?? 1,
      title: (json['title'] as String?) ?? '',
      description: (json['body'] as String?) ?? '',
    );
  }

  /// Converts this [Course] into the JSON body expected by
  /// JSONPlaceholder's `/posts` POST and PUT endpoints.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': instructorId,
      'title': title,
      'body': description,
    };
  }

  Course copyWith({
    int? id,
    int? instructorId,
    String? title,
    String? description,
  }) {
    return Course(
      id: id ?? this.id,
      instructorId: instructorId ?? this.instructorId,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }
}
