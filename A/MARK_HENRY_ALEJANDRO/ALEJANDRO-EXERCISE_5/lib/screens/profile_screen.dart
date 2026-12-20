import 'package:flutter/material.dart';

import '../models/profile_info.dart';
import '../widgets/info_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const infos = <ProfileInfo>[
    ProfileInfo(icon: Icons.school_outlined, label: 'Education', value: 'BS Information Technology'),
    ProfileInfo(icon: Icons.account_balance_outlined, label: 'University', value: 'West Visayas State University'),
    ProfileInfo(icon: Icons.groups_outlined, label: 'Year and Section', value: 'BSIT 3A'),
    ProfileInfo(icon: Icons.code, label: 'Technical Skills', value: 'HTML, CSS, JavaScript, Java, MySQL'),
    ProfileInfo(icon: Icons.interests_outlined, label: 'Interests', value: 'Software development, AI, UI/UX design, and photography'),
    ProfileInfo(icon: Icons.work_outline, label: 'Career Goal', value: 'Software developer'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/profile.jpg',
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        semanticLabel: 'Photo of Mark Henry Alejandro',
                        errorBuilder: (context, error, stackTrace) => Semantics(
                          label: 'Profile photo not added yet',
                          child: Container(
                            width: 96,
                            height: 96,
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.person_outline, size: 48),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mark Henry Alejandro', style: theme.textTheme.headlineSmall),
                          const SizedBox(height: 4),
                          Text('Future Software Developer', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Personal Information', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [for (final info in infos) InfoTile(info: info)],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My Biography', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Text(
                          'I am an Information Technology student at West Visayas State University. I enjoy developing software, designing user interfaces, and exploring artificial intelligence and new technologies. I want to build useful digital solutions while continuing to improve my technical and creative skills.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
