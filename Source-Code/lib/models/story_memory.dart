class StoryMemory {
  const StoryMemory({
    required this.id,
    required this.title,
    required this.grandparent,
    required this.story,
    required this.createdAt,
    required this.iconCodePoint,
    required this.colorValue,
  });

  final String id;
  final String title;
  final String grandparent;
  final String story;
  final DateTime createdAt;
  final int iconCodePoint;
  final int colorValue;

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'grandparent': grandparent,
        'story': story,
        'createdAt': createdAt.toIso8601String(),
        'iconCodePoint': iconCodePoint,
        'colorValue': colorValue,
      };

  factory StoryMemory.fromJson(Map<String, dynamic> json) => StoryMemory(
        id: json['id'] as String,
        title: json['title'] as String,
        grandparent: json['grandparent'] as String,
        story: json['story'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        iconCodePoint: json['iconCodePoint'] as int,
        colorValue: json['colorValue'] as int,
      );
}

const demoMemories = <StoryMemory>[
  StoryMemory(
    id: 'memory-1',
    title: 'The secret to Sunday sauce',
    grandparent: 'Nana Rose',
    story: '“A little patience, a little basil, and never measure the garlic.” '
        'Nana told us how her mother taught her to make Sunday sauce in a tiny '
        'Brooklyn kitchen. The whole family would gather around the table, and '
        'there was always enough for one more.',
    createdAt: DateTime(2026, 12, 14),
    iconCodePoint: 0xe3e7,
    colorValue: 0xFFE9BDA9,
  ),
  StoryMemory(
    id: 'memory-2',
    title: 'A garden of his own',
    grandparent: 'Grandpa Frank',
    story: 'When Grandpa came home from work, he would head straight to the '
        'backyard. He started with three tomato plants and, over the years, '
        'turned the whole garden into a place where every grandchild had their '
        'own little patch of earth.',
    createdAt: DateTime(2026, 11, 28),
    iconCodePoint: 0xe3a7,
    colorValue: 0xFFC9D8B9,
  ),
  StoryMemory(
    id: 'memory-3',
    title: 'Our first dance',
    grandparent: 'Nana Rose',
    story: 'They met at a neighborhood dance in the summer of 1962. The band '
        'was playing softly, and Frank asked Rose to dance before he even knew '
        'her name. They still remember the song that was playing.',
    createdAt: DateTime(2026, 10, 4),
    iconCodePoint: 0xe405,
    colorValue: 0xFFE8D398,
  ),
];
