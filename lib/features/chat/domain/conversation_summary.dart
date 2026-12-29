class ConversationSummary {
  const ConversationSummary({
    required this.mode,
    required this.highlights,
    required this.actions,
  });
  factory ConversationSummary.fromJson(Map<String, dynamic> json) =>
      ConversationSummary(
        mode: json['mode'] as String,
        highlights: (json['highlights'] as List<dynamic>).cast<String>(),
        actions: (json['actions'] as List<dynamic>).cast<String>(),
      );
  final String mode;
  final List<String> highlights;
  final List<String> actions;
}
