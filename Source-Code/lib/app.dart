import 'dart:convert';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/story_memory.dart';
import 'theme/app_theme.dart';

class GrandparentBoxApp extends StatefulWidget {
  const GrandparentBoxApp({super.key});

  @override
  State<GrandparentBoxApp> createState() => _GrandparentBoxAppState();
}

class _GrandparentBoxAppState extends State<GrandparentBoxApp> {
  static const _storageKey = 'grandparentbox.memories';
  final List<StoryMemory> _memories = List.of(demoMemories);
  int _selectedIndex = 0;
  String _draftPrompt = '';

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final preferences = await SharedPreferences.getInstance();
    final savedMemories = preferences.getString(_storageKey);
    if (savedMemories == null || !mounted) return;

    try {
      final decoded = jsonDecode(savedMemories) as List<dynamic>;
      setState(() {
        _memories
          ..clear()
          ..addAll(
            decoded.map(
              (item) =>
                  StoryMemory.fromJson(Map<String, dynamic>.from(item as Map)),
            ),
          );
      });
    } on FormatException {
      // Keep the example collection if a saved value is malformed.
    } on TypeError {
      // Keep the example collection if a saved value has an older schema.
    }
  }

  Future<void> _saveMemories() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_memories.map((memory) => memory.toJson()).toList()),
    );
  }

  Future<void> _addMemory({
    required String title,
    required String grandparent,
    required String story,
  }) async {
    final memory = StoryMemory(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      grandparent: grandparent,
      story: story.trim(),
      createdAt: DateTime.now(),
      iconCodePoint: Icons.auto_stories_rounded.codePoint,
      colorValue: _memoryColors[_memories.length % _memoryColors.length]
          .toARGB32(),
    );
    setState(() {
      _memories.insert(0, memory);
      _draftPrompt = '';
      _selectedIndex = 1;
    });
    await _saveMemories();
  }

  void _openMemory(StoryMemory memory) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MemoryDetailSheet(memory: memory),
    );
  }

  void _startWithPrompt(String prompt) {
    setState(() {
      _draftPrompt = prompt;
      _selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrandparentBox',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            HomeTab(
              memories: _memories,
              onCreateMemory: () => setState(() => _selectedIndex = 2),
              onUsePrompt: _startWithPrompt,
              onSeeAll: () => setState(() => _selectedIndex = 1),
              onOpenMemory: _openMemory,
            ),
            StoriesTab(memories: _memories, onOpenMemory: _openMemory),
            CreateMemoryTab(onSave: _addMemory, prompt: _draftPrompt),
            const FamilyTab(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: 'Stories',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon: Icon(Icons.add_circle_rounded),
              label: 'Add memory',
            ),
            NavigationDestination(
              icon: Icon(Icons.diversity_3_outlined),
              selectedIcon: Icon(Icons.diversity_3_rounded),
              label: 'Family',
            ),
          ],
        ),
      ),
    );
  }
}

const _memoryColors = [
  Color(0xFFEAC5B3),
  Color(0xFFCAD6BB),
  Color(0xFFE8D6A9),
  Color(0xFFD8C8DF),
];

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.memories,
    required this.onCreateMemory,
    required this.onUsePrompt,
    required this.onSeeAll,
    required this.onOpenMemory,
  });

  final List<StoryMemory> memories;
  final VoidCallback onCreateMemory;
  final ValueChanged<String> onUsePrompt;
  final VoidCallback onSeeAll;
  final ValueChanged<StoryMemory> onOpenMemory;

  @override
  Widget build(BuildContext context) {
    final latest = memories.take(2).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        children: [
          const _BrandHeader(),
          const SizedBox(height: 18),
          Text(
            'Good morning, Maya',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppTheme.muted),
          ),
          const SizedBox(height: 6),
          Text(
            'The stories we carry\nmake us who we are.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: 29,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 17),
          _KeepsakeHero(onTap: onCreateMemory),
          const SizedBox(height: 20),
          _DailyPromptCard(onTap: () => onUsePrompt(_dailyPrompt)),
          const SizedBox(height: 24),
          _SectionHeading(
            title: 'Recently tucked away',
            action: 'See all',
            onTap: onSeeAll,
          ),
          const SizedBox(height: 12),
          if (latest.isEmpty)
            const _EmptyMemories()
          else
            ...latest.map(
              (memory) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MemoryListTile(
                  memory: memory,
                  onTap: () => onOpenMemory(memory),
                ),
              ),
            ),
          const SizedBox(height: 16),
          _FamilyNote(count: memories.length),
        ],
      ),
    );
  }
}

class StoriesTab extends StatefulWidget {
  const StoriesTab({
    super.key,
    required this.memories,
    required this.onOpenMemory,
  });

  final List<StoryMemory> memories;
  final ValueChanged<StoryMemory> onOpenMemory;

  @override
  State<StoriesTab> createState() => _StoriesTabState();
}

class _StoriesTabState extends State<StoriesTab> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Everyone';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filtered = widget.memories.where((memory) {
      final matchesPerson =
          _selectedFilter == 'Everyone' ||
          memory.grandparent == _selectedFilter;
      final matchesQuery =
          '${memory.title} ${memory.story} ${memory.grandparent}'
              .toLowerCase()
              .contains(query);
      return matchesPerson && matchesQuery;
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        children: [
          Text(
            'The story box',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Little pieces of your family, kept close.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search stories or people',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: ['Everyone', 'Nana Rose', 'Grandpa Frank'].map((filter) {
              return ChoiceChip(
                label: Text(filter),
                selected: _selectedFilter == filter,
                onSelected: (_) => setState(() => _selectedFilter = filter),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text(
            '${filtered.length} ${filtered.length == 1 ? 'memory' : 'memories'}',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppTheme.muted),
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            const _EmptyMemories()
          else
            ...filtered.map(
              (memory) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MemoryListTile(
                  memory: memory,
                  onTap: () => widget.onOpenMemory(memory),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CreateMemoryTab extends StatefulWidget {
  const CreateMemoryTab({
    super.key,
    required this.onSave,
    required this.prompt,
  });

  final Future<void> Function({
    required String title,
    required String grandparent,
    required String story,
  })
  onSave;
  final String prompt;

  @override
  State<CreateMemoryTab> createState() => _CreateMemoryTabState();
}

class _CreateMemoryTabState extends State<CreateMemoryTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _storyController = TextEditingController();
  String _grandparent = 'Nana Rose';
  bool _isSaving = false;

  static const _prompts = [
    'What did home smell like when you were little?',
    'How did you and Grandma meet?',
    'What is something you learned from your parents?',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CreateMemoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.prompt.isNotEmpty && widget.prompt != oldWidget.prompt) {
      _usePrompt(widget.prompt);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await widget.onSave(
      title: _titleController.text,
      grandparent: _grandparent,
      story: _storyController.text,
    );
    _titleController.clear();
    _storyController.clear();
    if (mounted) setState(() => _isSaving = false);
  }

  void _usePrompt(String prompt) {
    _storyController.text = '$prompt\n\n';
    _storyController.selection = TextSelection.collapsed(
      offset: _storyController.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          children: [
            Text(
              'Save a memory',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Every story deserves a place to live.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppTheme.muted),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.softPeach,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.favorite_rounded, color: AppTheme.terracotta),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'There is no perfect way to tell it. Write it just as you remember it.',
                      style: TextStyle(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('WHO IS THIS STORY FROM?', style: _eyebrowStyle),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _grandparent,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              items: const [
                DropdownMenuItem(value: 'Nana Rose', child: Text('Nana Rose')),
                DropdownMenuItem(
                  value: 'Grandpa Frank',
                  child: Text('Grandpa Frank'),
                ),
              ],
              onChanged: (value) =>
                  setState(() => _grandparent = value ?? _grandparent),
            ),
            const SizedBox(height: 20),
            Text('GIVE IT A NAME', style: _eyebrowStyle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'A title for this memory',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Add a short title first'
                  : null,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('TELL THE STORY', style: _eyebrowStyle),
                const Icon(
                  Icons.auto_stories_outlined,
                  size: 20,
                  color: AppTheme.terracotta,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _storyController,
              minLines: 7,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Start wherever the memory takes you…',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Write a few words to save this memory'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('NEED A LITTLE NUDGE?', style: _eyebrowStyle),
            const SizedBox(height: 10),
            ..._prompts.map(
              (prompt) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _usePrompt(prompt),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 19,
                          color: AppTheme.terracotta,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            prompt,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                        const Icon(Icons.add_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_alt_rounded),
                label: Text(_isSaving ? 'Saving…' : 'Tuck this memory away'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FamilyTab extends StatefulWidget {
  const FamilyTab({super.key});

  @override
  State<FamilyTab> createState() => _FamilyTabState();
}

class _FamilyTabState extends State<FamilyTab> {
  final List<_FamilyMember> _members = [
    const _FamilyMember(
      name: 'Nana Rose',
      relation: 'Grandmother · Mom’s side',
      initials: 'NR',
      color: Color(0xFFEAC5B3),
    ),
    const _FamilyMember(
      name: 'Grandpa Frank',
      relation: 'Grandfather · Mom’s side',
      initials: 'GF',
      color: Color(0xFFCAD6BB),
    ),
    const _FamilyMember(
      name: 'Maya',
      relation: 'You · Story keeper',
      initials: 'M',
      color: Color(0xFFD8C8DF),
    ),
  ];

  Future<void> _addMember() async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add to your family circle'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Their name'),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            child: const Text('Add person'),
          ),
        ],
      ),
    );
    nameController.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    setState(
      () => _members.add(
        _FamilyMember(
          name: name,
          relation: 'Family member',
          initials: name
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((part) => part[0])
              .join()
              .toUpperCase(),
          color: _memoryColors[_members.length % _memoryColors.length],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        children: [
          Text(
            'Your family circle',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'The people behind every story.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppTheme.muted),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.ink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.diversity_3_rounded,
                  color: Color(0xFFEBC4AB),
                  size: 34,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'A little closer, together',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_members.length} people in your circle',
                        style: const TextStyle(color: Color(0xFFD2C8BF)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _SectionHeading(title: 'Family members'),
          const SizedBox(height: 12),
          ..._members.map(
            (member) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: member.color,
                      child: Text(
                        member.initials,
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            member.relation,
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addMember,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Add someone to the circle'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Stories stay on this device for now. Share this phone with someone you love while you collect them together.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.muted,
              height: 1.45,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SvgPicture.asset(
        'assets/grandparentbox_logo.svg',
        width: 46,
        height: 46,
        semanticsLabel: 'GrandparentBox family logo',
      ),
      const SizedBox(width: 10),
      Text(
        'grandparentbox',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      ),
      const Spacer(),
      const CircleAvatar(
        radius: 21,
        backgroundColor: AppTheme.softLavender,
        child: Text(
          'M',
          style: TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

class _KeepsakeHero extends StatelessWidget {
  const _KeepsakeHero({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.fromLTRB(19, 17, 15, 17),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFBD7058), Color(0xFF945542)],
      ),
      borderRadius: BorderRadius.circular(26),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24945542),
          blurRadius: 18,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          right: -37,
          top: -53,
          child: Container(
            width: 156,
            height: 156,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 24,
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFFF2D7A8),
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'A FAMILY KEEPSAKE',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Every story starts\nwith a little moment.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      height: 1.13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Keep their memories close.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 13),
                  FilledButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Write a memory'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF8F1),
                      foregroundColor: AppTheme.ink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 40),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33704437),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SvgPicture.asset(
                      'assets/grandparentbox_logo.svg',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _DailyPromptCard extends StatelessWidget {
  const _DailyPromptCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.softLavender,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.question_answer_rounded,
                color: AppTheme.plum,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A QUESTION FOR TODAY',
                    style: TextStyle(
                      color: AppTheme.plum,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    _dailyPrompt,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppTheme.plum,
              size: 19,
            ),
          ],
        ),
      ),
    ),
  );
}

const _dailyPrompt = 'What was your favorite family tradition?';

class MemoryListTile extends StatelessWidget {
  const MemoryListTile({super.key, required this.memory, required this.onTap});

  final StoryMemory memory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(memory.colorValue);
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 68,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  color: AppTheme.ink.withValues(alpha: 0.75),
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      memory.grandparent.toUpperCase(),
                      style: const TextStyle(
                        color: AppTheme.terracotta,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      memory.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatDate(memory.createdAt),
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class MemoryDetailSheet extends StatelessWidget {
  const MemoryDetailSheet({super.key, required this.memory});

  final StoryMemory memory;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.muted.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Color(memory.colorValue),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: AppTheme.ink,
              size: 26,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            memory.grandparent.toUpperCase(),
            style: const TextStyle(
              color: AppTheme.terracotta,
              fontWeight: FontWeight.w800,
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            memory.title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            _formatDate(memory.createdAt),
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                memory.story,
                style: const TextStyle(fontSize: 16, height: 1.7),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Icon(
                Icons.favorite_rounded,
                size: 17,
                color: AppTheme.terracotta,
              ),
              SizedBox(width: 7),
              Text(
                'Kept with love',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action, this.onTap});

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onTap,
          child: Text(
            action!,
            style: const TextStyle(
              color: AppTheme.terracotta,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ],
  );
}

class _FamilyNote extends StatelessWidget {
  const _FamilyNote({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.favorite_border_rounded,
        color: AppTheme.terracotta,
        size: 17,
      ),
      const SizedBox(width: 8),
      Text(
        '$count memories, made to be passed down.',
        style: const TextStyle(color: AppTheme.muted, fontSize: 12.5),
      ),
    ],
  );
}

class _EmptyMemories extends StatelessWidget {
  const _EmptyMemories();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Column(
      children: [
        Icon(Icons.menu_book_rounded, color: AppTheme.terracotta, size: 30),
        SizedBox(height: 10),
        Text(
          'Nothing tucked away just yet',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 4),
        Text(
          'The next family story starts with a conversation.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.muted, height: 1.4),
        ),
      ],
    ),
  );
}

class _FamilyMember {
  const _FamilyMember({
    required this.name,
    required this.relation,
    required this.initials,
    required this.color,
  });

  final String name;
  final String relation;
  final String initials;
  final Color color;
}

const _eyebrowStyle = TextStyle(
  color: AppTheme.muted,
  fontSize: 10,
  fontWeight: FontWeight.w800,
  letterSpacing: 0.85,
);

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
