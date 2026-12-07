import 'package:flutter/material.dart';

import '../models/person.dart';
import 'favourite_button.dart';
import 'person_avatar.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    this.onTap,
    this.onLongPress,
    this.showNote = false,
  });

  final Person person;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    final note = person.note;
    final hasNote = showNote && note != null;
    return ListTile(
      leading: PersonAvatar(url: person.thumbnail),
      title: Text(person.fullName),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}'
        '${hasNote ? '\n📝 $note' : ''}',
      ),
      isThreeLine: hasNote,
      trailing: FavouriteButton(person: person),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
