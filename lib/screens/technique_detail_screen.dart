import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TechniqueDetailScreen extends StatelessWidget {
  final String techniqueId;
  final String recipeTitle;

  const TechniqueDetailScreen({
    super.key,
    required this.techniqueId,
    required this.recipeTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final docRef = FirebaseFirestore.instance
        .collection('techniques')
        .doc(techniqueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flavor Boost'),
      ),
      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: docRef.get(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snap.hasData || !snap.data!.exists) {
              return const Center(
                child: Text('Flavor boost details not found.'),
              );
            }

            final data = snap.data!.data() ?? {};

            final String title =
                (data['displayName'] ?? data['title'] ?? 'Flavor Boost')
                    .toString()
                    .trim();

            final String description = (data['description'] ??
                    'The flavor boost enhances the aroma significantly.')
                .toString()
                .trim();

            final String? batchTip =
                (data['batchTip'] is String &&
                        data['batchTip'].toString().trim().isNotEmpty)
                    ? data['batchTip'].toString().trim()
                    : null;

            List<String> normalizeList(dynamic value) {
              if (value == null) return [];
              if (value is List) {
                return value
                    .whereType<String>()
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
              }
              return [];
            }

            final ingredients = normalizeList(data['ingredients']);
            final steps = normalizeList(data['steps']);

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'For: $recipeTitle',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.35,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'How to do it',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (steps.isEmpty)
                    Text(
                      'Steps coming soon.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                    )
                  else
                    ...List.generate(steps.length, (i) {
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}.',
                              style:
                                  theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                steps[i],
                                style:
                                    theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                  const SizedBox(height: 14),

                  if (ingredients.isNotEmpty)
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        'Ingredients',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: ingredients.map((ing) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text('•  '),
                              Expanded(
                                child: Text(
                                  ing,
                                  style:
                                      theme.textTheme.bodyLarge?.copyWith(
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 14),

                  Text(
                    'Works well on stovetop, Instant Pot, or microwave (30–40 seconds).',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      height: 1.3,
                    ),
                  ),

                  if (batchTip != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F5E8),
                        borderRadius:
                            BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE6D9B8),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                size: 18,
                                color: Color(0xFF8D6E63),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Make Ahead Tip',
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            batchTip,
                            style:
                                theme.textTheme.bodyMedium?.copyWith(
                              height: 1.35,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
