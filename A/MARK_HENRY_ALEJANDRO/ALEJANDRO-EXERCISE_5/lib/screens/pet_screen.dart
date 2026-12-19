import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {

  static const _animalName = 'Dowgie';
  static const _animalDescription = 'My favorite animal';
  static const _soundButtonLabel = 'Play meow';

  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<void> _completion;
  bool _isPlaying = false;
  bool _isFavorite = false;
  int _playCount = 0;

  @override
  void initState() {
    super.initState();
    _completion = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  Future<void> _playSound() async {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    try {
      await _player.play(AssetSource('sounds/pet_sound.mp3'));
      if (!mounted) return;
      setState(() => _playCount++);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to play sound. Check the pet sound asset.')),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_completion.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onDoubleTap: () => setState(() => _isFavorite = !_isFavorite),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: AspectRatio(
                          aspectRatio: 4 / 3,
                          child: Image.asset(
                            'assets/images/pet.jpg',
                            fit: BoxFit.cover,
                            semanticLabel: 'Photo of $_animalName',
                            errorBuilder: (context, error, stackTrace) => Semantics(
                              label: 'Animal photo not added yet',
                              child: ColoredBox(
                                color: theme.colorScheme.surfaceContainerHighest,
                                child: const Center(child: Icon(Icons.pets, size: 72)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_isFavorite)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(Icons.favorite, color: theme.colorScheme.onPrimaryContainer, semanticLabel: 'Favorited'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text('Double-tap the photo to toggle the heart.', textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                const SizedBox(height: 20),
                Text(_animalName, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                Text(_animalDescription, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isPlaying ? null : _playSound,
                  icon: const Icon(Icons.volume_up),
                  label: Text(_isPlaying ? 'Playing...' : _soundButtonLabel),
                ),
                const SizedBox(height: 16),
                Text(
                  'Sound played $_playCount ${_playCount == 1 ? 'time' : 'times'}.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
