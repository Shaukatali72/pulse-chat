class Message {
  const Message(this.author, this.text);
  factory Message.fromJson(Map<String, dynamic> json) =>
      Message(json['author'] as String, json['text'] as String);
  final String author;
  final String text;
}

class Room {
  const Room(this.id, this.name, this.subtitle);
  final String id;
  final String name;
  final String subtitle;
}

const rooms = [
  Room('studio', 'Design studio', 'Product & design'),
  Room('engineering', 'Engineering', 'Build together'),
  Room('weekend', 'Weekend plans', 'Friends'),
];
