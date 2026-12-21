import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'config.dart';
import 'data/cms/contentful_pick_source.dart';
import 'data/pick_source.dart';
import 'screens/shelf_screen.dart';

// ---------------------------------------------------------------------------
// Profile constants
// ---------------------------------------------------------------------------
const String kFullName = 'Winbealle Baylon';
const String kTagline = 'BSIT student who loves going to the gym and coding.';
const String kMyPhoto = 'assets/images/me.jpg';

const String kPetName = 'Raph';
const String kPetSoundWord = 'barked';
const String kPetPhoto = 'assets/images/pet.JPG';
const String kPetSound = 'sounds/pet_sound.m4a';

const String kBiography =
    'My name is Winbealle Baylon, and I grew up in Dumga, Makato, Aklan. I completed my high school '
    'education at Regional Science High School for Region VI, and I am currently studying Bachelor of '
    'Science in Information Technology at West Visayas State University. In my free time, I enjoy going to '
    'the gym, playing Valorant, and playing basketball. I am passionate about technology and interested '
    'in learning new skills that will help me grow in the field of programming. My goal is to become a '
    'successful software developer who can create useful, innovative, and reliable applications that '
    'solve real-world problems. I hope to continue improving my skills, gain valuable experience, and '
    'build a successful career in the technology industry.';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit 7 Exercise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeShell(),
    );
  }
}

// ---------------------------------------------------------------------------
// Part A. HomeShell: NavigationBar + IndexedStack.
//
// A.a  IndexedStack builds all three pages once and only shows the selected
//      one, so each page keeps its State when you switch tabs. That is why
//      the bark count on the Pet page survives a trip to Profile and back
//      (with _screens[_selectedIndex] the Pet page would be rebuilt from
//      scratch and the count would go back to 0).
// A.b  Gallery is the third destination and the third child of the stack.
//
// Unit 7, Part A: Shelf is the fourth destination and the fourth child. The
// http.Client and the PickSource are made once here and handed down, so the
// whole app shares one connection pool instead of one per screen.
// ---------------------------------------------------------------------------
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  /// One client for the whole app, closed when the shell goes away.
  final http.Client _client = http.Client();

  /// null when no CMS was passed in; the My Picks tab then says what to do.
  late final PickSource? _pickSource = hasCmsConfig
      ? ContentfulPickSource(
          _client,
          spaceId: cmsSpace,
          token: cmsToken,
          environment: cmsEnvironment,
        )
      : null;

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Each page supplies its own Scaffold + AppBar, so the shell only owns
    // the body and the NavigationBar.
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const ProfileScreen(),
          const PetScreen(),
          const GalleryScreen(),
          ShelfScreen(client: _client, source: _pickSource),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'My Pet',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Gallery',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(Icons.collections_bookmark),
            label: 'Shelf',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile data
// ---------------------------------------------------------------------------
class ProfileInfo {
  final IconData icon;
  final String label;
  final String value;

  const ProfileInfo({
    required this.icon,
    required this.label,
    required this.value,
  });
}

// Part C.a: Hobbies is no longer one of these rows; it has its own card below.
const List<ProfileInfo> kInfos = [
  ProfileInfo(icon: Icons.cake, label: 'Birthdate', value: 'July 14, 2006'),
  ProfileInfo(icon: Icons.home, label: 'Address', value: 'Makato, Philippines'),
  ProfileInfo(
    icon: Icons.email,
    label: 'Email',
    value: 'winbealle.baylon@wvsu.edu.ph',
  ),
  ProfileInfo(
    icon: Icons.phone_android,
    label: 'Phone Number',
    value: '09672904031',
  ),
  ProfileInfo(
    icon: Icons.school,
    label: 'Education',
    value: 'West Visayas State University',
  ),
  ProfileInfo(
    icon: Icons.computer,
    label: 'Course',
    value: 'Bachelor of Science in Information Technology',
  ),
];

// Part C.a: at least 5 hobbies, shown as Chips in a Wrap.
const List<String> kHobbies = [
  'Coding',
  'Going to the gym',
  'Playing Valorant',
  'Basketball',
  'Learning new tech',
];

// Part C.b: one class slot per row of the schedule table.
class ClassSlot {
  final String day;
  final String time;
  final String subject;

  const ClassSlot({
    required this.day,
    required this.time,
    required this.subject,
  });
}

// My real class schedule, BSIT 3-B, SY 2026-2027 First Semester.
// One row per meeting, so a subject that meets twice appears twice.
const List<ClassSlot> kSchedule = [
  ClassSlot(day: 'Mon', time: '9:00-12:00', subject: 'CIT 251 Security Compliance'),
  ClassSlot(day: 'Mon', time: '1:00-3:00', subject: 'CIT 212 Networking 2'),
  ClassSlot(day: 'Mon', time: '3:00-6:00', subject: 'CC 207B App Development'),
  ClassSlot(day: 'Tue', time: '7:00-9:00', subject: 'CIT 210 Web Systems'),
  ClassSlot(day: 'Tue', time: '11:30-1:00', subject: 'BA 234 Technopreneurship'),
  ClassSlot(day: 'Tue', time: '1:00-2:30', subject: 'CC 208 Methods of Research'),
  ClassSlot(day: 'Tue', time: '3:00-6:00', subject: 'CIT 213 HCI 2'),
  ClassSlot(day: 'Wed', time: '10:00-12:00', subject: 'CIT 251 Security Compliance'),
  ClassSlot(day: 'Wed', time: '1:00-4:00', subject: 'CIT 212 Networking 2'),
  ClassSlot(day: 'Wed', time: '4:00-6:00', subject: 'CC 207B App Development'),
  ClassSlot(day: 'Thu', time: '7:00-10:00', subject: 'CIT 210 Web Systems'),
  ClassSlot(day: 'Thu', time: '11:30-1:00', subject: 'BA 234 Technopreneurship'),
  ClassSlot(day: 'Thu', time: '1:00-2:30', subject: 'CC 208 Methods of Research'),
  ClassSlot(day: 'Thu', time: '4:00-6:00', subject: 'CIT 213 HCI 2'),
];

// ---------------------------------------------------------------------------
// Profile screen
// ---------------------------------------------------------------------------
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(kFullName),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // Part C.c: the whole page scrolls, so nothing overflows on a small phone.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          // stretch so every Card is the full width of the page.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ProfilePhoto(),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kFullName, style: textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(kTagline, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [for (final info in kInfos) InfoTile(info: info)],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const HobbiesCard(),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Biography', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(kBiography, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const ScheduleCard(),
          ],
        ),
      ),
    );
  }
}

class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        kMyPhoto,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        semanticLabel: 'Photo of $kFullName',
        // Fallback so the app still runs if the photo is missing.
        errorBuilder: (context, error, stackTrace) => Container(
          width: 96,
          height: 96,
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.person,
            size: 56,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  final ProfileInfo info;

  const InfoTile({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      leading: Icon(info.icon, color: Theme.of(context).colorScheme.primary),
      title: Text(info.label, style: textTheme.labelLarge),
      subtitle: Text(info.value, style: textTheme.bodyMedium),
    );
  }
}

// ---------------------------------------------------------------------------
// Part C.a. Hobbies as Chips inside a Wrap.
// ---------------------------------------------------------------------------
class HobbiesCard extends StatelessWidget {
  const HobbiesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Hobbies', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            // Wrap moves a chip to the next line instead of overflowing.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final hobby in kHobbies) Chip(label: Text(hobby)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Part C.b. Class schedule as a Table.
// ---------------------------------------------------------------------------
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({super.key});

  // One padded cell. Every TableRow must have the same number of cells.
  Widget _cell(String text, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Text(
        text,
        style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Class Schedule', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Table(
              border: TableBorder.all(color: colorScheme.outlineVariant),
              // Day and Time are fixed; Subject takes whatever is left.
              columnWidths: const {
                0: FixedColumnWidth(52),
                1: FixedColumnWidth(104),
                2: FlexColumnWidth(),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: colorScheme.primaryContainer),
                  children: [
                    _cell('Day', bold: true),
                    _cell('Time', bold: true),
                    _cell('Subject', bold: true),
                  ],
                ),
                for (final slot in kSchedule)
                  TableRow(
                    children: [
                      _cell(slot.day),
                      _cell(slot.time),
                      _cell(slot.subject),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Part B. Gallery
// ---------------------------------------------------------------------------
class Photo {
  final String asset;
  final String caption;

  const Photo({required this.asset, required this.caption});
}

// My own photos, in assets/images/gallery/.
const List<Photo> kPhotos = [
  Photo(
    asset: 'assets/images/gallery/recognition_day.jpg',
    caption: 'Recognition day',
  ),
  Photo(
    asset: 'assets/images/gallery/cit251_first_day.jpg',
    caption: 'First day of CIT 251',
  ),
  Photo(
    asset: 'assets/images/gallery/computer_lab.jpg',
    caption: 'Class in the lab',
  ),
  Photo(
    asset: 'assets/images/gallery/campus_break.jpg',
    caption: 'Break time on campus',
  ),
  Photo(
    asset: 'assets/images/gallery/after_class.jpg',
    caption: 'Hanging out after class',
  ),
  Photo(
    asset: 'assets/images/gallery/rainy_wvsu.jpg',
    caption: 'Rainy day at WVSU',
  ),
];

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  // Part B.e: only one photo can be the favorite, so one nullable asset path
  // is all the state we need. null means "no favorite yet".
  String? _favoriteAsset;

  Future<void> _open(Photo photo) async {
    // push<bool> completes with what PhotoScreen pops:
    // true from "Make favorite", null from the back arrow.
    final bool? makeFavorite = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PhotoScreen(photo: photo)),
    );
    if (!mounted) return;
    if (makeFavorite == true) {
      setState(() => _favoriteAsset = photo.asset);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Gallery'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: GridView.extent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        padding: const EdgeInsets.all(8),
        children: [
          for (final photo in kPhotos)
            PhotoTile(
              photo: photo,
              isFavorite: photo.asset == _favoriteAsset,
              onTap: () => _open(photo),
            ),
        ],
      ),
    );
  }
}

class PhotoTile extends StatelessWidget {
  final Photo photo;
  final bool isFavorite;
  final VoidCallback onTap;

  const PhotoTile({
    super.key,
    required this.photo,
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      // Stack lets the star sit on top of the photo.
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              photo.asset,
              fit: BoxFit.cover,
              semanticLabel: photo.caption,
              errorBuilder: (context, error, stackTrace) => Container(
                color: colorScheme.secondaryContainer,
                child: Icon(
                  Icons.broken_image,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
          if (isFavorite)
            const Positioned(
              top: 6,
              right: 6,
              child: Icon(Icons.star, color: Colors.amber, size: 30),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Part B.d. PhotoScreen: one photo, large, with a "Make favorite" button.
// ---------------------------------------------------------------------------
class PhotoScreen extends StatelessWidget {
  final Photo photo;

  const PhotoScreen({super.key, required this.photo});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(photo.caption),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  photo.asset,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  semanticLabel: photo.caption,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: colorScheme.secondaryContainer,
                    child: Icon(
                      Icons.broken_image,
                      size: 96,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                // Pop with true so the gallery knows to save this favorite.
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.star),
                label: const Text('Make favorite'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pet screen (StatefulWidget + setState)
// ---------------------------------------------------------------------------
class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  // Created once, released in dispose().
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _isLiked = false;
  int _playCount = 0;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _player.dispose(); // release what you created
    super.dispose();
  }

  Future<void> _playSound() async {
    setState(() {
      _isPlaying = true;
      _playCount++;
    });
    try {
      // AssetSource looks inside the assets/ folder
      await _player.play(AssetSource(kPetSound));
    } catch (e) {
      // If the sound file is missing/unplayable, re-enable the button.
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  // Part D.b. Ask first, then reset only on a clear "Reset".
  Future<void> _confirmReset() async {
    final bool? answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset the count?'),
        content: Text(
          '$kPetName has $kPetSoundWord $_playCount '
          '${_playCount == 1 ? 'time' : 'times'}. Start again from zero?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    // null (tapped outside) and false both mean "leave the count alone".
    if (answer == true) {
      setState(() => _playCount = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meet $kPetName'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Photo with double-tap heart
            GestureDetector(
              onDoubleTap: () => setState(() => _isLiked = !_isLiked),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AspectRatio(
                      aspectRatio: 7 / 3,
                      child: Image.asset(
                        kPetPhoto,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        semanticLabel: 'Photo of $kPetName, my pet',
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: colorScheme.secondaryContainer,
                          child: Icon(
                            Icons.pets,
                            size: 96,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_isLiked)
                    Icon(Icons.favorite, size: 96, color: colorScheme.error),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Double-tap the photo to give $kPetName a heart',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            // Sound button
            FilledButton.icon(
              onPressed: _isPlaying ? null : _playSound,
              icon: const Icon(Icons.volume_up),
              label: Text(_isPlaying ? 'Playing...' : 'Play $kPetName\'s sound'),
            ),
            const SizedBox(height: 16),
            // Counter
            Text(
              '$kPetName has $kPetSoundWord $_playCount '
              '${_playCount == 1 ? 'time' : 'times'}.',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            // Part D.a. Disabled while the count is 0.
            OutlinedButton.icon(
              onPressed: _playCount == 0 ? null : _confirmReset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset count'),
            ),
          ],
        ),
      ),
    );
  }
}
