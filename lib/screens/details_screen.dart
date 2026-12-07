import 'package:flutter/material.dart';

import '../models/person.dart';
import '../widgets/favourite_button.dart';
import '../widgets/person_avatar.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  static String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  @override
  Widget build(BuildContext context) {
    final p = person;
    final note = p.note;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.fullName),
        actions: [FavouriteButton(person: p)],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          Center(child: PersonAvatar(url: p.picture, size: 128)),
          const SizedBox(height: 12),
          Center(
            child: Text(
              p.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          _Row(icon: Icons.email, label: 'Email', value: p.email),
          _Row(icon: Icons.phone, label: 'Phone', value: p.phone),
          _Row(
            icon: Icons.home,
            label: 'Address',
            value: '${p.city}, ${p.country}, ${p.postcode}',
          ),
          _Row(
            icon: Icons.cake,
            label: 'Birthday',
            value: '${_date(p.birthday)} (age ${p.age})',
          ),
          _Row(
            icon: Icons.place,
            label: 'Coordinates',
            value: '${p.latitude}, ${p.longitude}',
          ),
          _Row(icon: Icons.flag, label: 'Nationality', value: p.nat),
          _Row(icon: Icons.badge, label: 'ID', value: p.idValue ?? '—'),
          if (note != null) _Row(icon: Icons.notes, label: 'Note', value: note),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(value),
      subtitle: Text(label),
    );
  }
}
