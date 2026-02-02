import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'technique_detail_screen.dart';

class FlavorBoostListScreen extends StatelessWidget {
  final String familyId;

  const FlavorBoostListScreen({
    super.key,
    required this.familyId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final boostsRef = FirebaseFirestore.instance
        .collection('families')
        .doc(familyId)
        .collection('techniques')
        .where('category', isEqualTo: 'flavor_boost');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flavor Boosts'),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: boostsRef.snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No flavor boosts available yet.',
                  style: TextStyle(color: Colors.black54),
                ),
              );
            }

            final docs = snap.data!.docs;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Intro line
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Text(
                    "Small techniques that quietly elevate extra flavors and aroma.",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      height: 1.3,
                    ),
                  ),
                ),

                // List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();

                      final String title = (data['displayName'] ??
                              data['title'] ??
                              'Flavor Boost')
                          .toString()
                          .trim();

                      final String description =
                          (data['description'] ?? '').toString().trim();

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TechniqueDetailScreen(
                                familyId: familyId,
                                techniqueId: docs[index].id,
                                recipeTitle: 'Flavor Boost',
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ⭐ Star visual
                              Column(
                                children: const [
                                  Icon(
                                    Icons.auto_awesome,
                                    size: 18,
                                    color: Color(0xFFFFC107),
                                  ),
                                  SizedBox(height: 2),
                                  Icon(
                                    Icons.auto_awesome,
                                    size: 10,
                                    color: Color(0xFFFFE082),
                                  ),
                                ],
                              ),

                              const SizedBox(width: 12),

                              // Text content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (description.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: Colors.black87,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              const Icon(
                                Icons.chevron_right,
                                color: Colors.black45,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
