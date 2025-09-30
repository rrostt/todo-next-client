class TodoItem {
  String? id; // från API
  String text; // API-fältet heter 'title'
  bool done;

  TodoItem(this.text, {this.done = false, this.id});

  factory TodoItem.fromJson(Map<String, dynamic> j) => TodoItem(
    j['title'] as String,
    done: j['done'] as bool? ?? false,
    id: j['id']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'title': text,
    'done': done,
  }; // id skickas ej vid POST
}
