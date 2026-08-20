import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/kigali_landmarks.dart';

/// A resolved pickup/destination: a name plus the coordinates it maps to.
class ResolvedLocation {
  final String address;
  final LatLng coordinates;

  const ResolvedLocation({required this.address, required this.coordinates});
}

/// Autocomplete text field constrained to the pre-configured Kigali landmark
/// zones (spec §1: "Hyper-Local Kigali Integration"). Free-text street
/// addresses (e.g. "KK 354 St") are accepted as a label, but without a
/// geocoding service the app has no coordinates for them — the widget only
/// resolves a [ResolvedLocation] once the user picks one of the suggested
/// landmarks, and callers should treat an unresolved field as invalid.
class LandmarkLocationField extends StatelessWidget {
  final String label;
  final IconData icon;
  final ResolvedLocation? value;
  final ValueChanged<ResolvedLocation?> onChanged;

  const LandmarkLocationField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Autocomplete<KigaliLandmark>(
      displayStringForOption: (landmark) => landmark.name,
      initialValue: TextEditingValue(text: value?.address ?? ''),
      optionsBuilder: (textEditingValue) {
        if (textEditingValue.text.isEmpty) return KigaliLandmarks.all;
        final query = textEditingValue.text.toLowerCase();
        return KigaliLandmarks.all.where(
          (landmark) => landmark.name.toLowerCase().contains(query),
        );
      },
      onSelected: (landmark) => onChanged(
        ResolvedLocation(
          address: landmark.name,
          coordinates: landmark.coordinates,
        ),
      ),
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            hintText: 'e.g. Kimironko Market or KK 354 St',
            prefixIcon: Icon(icon),
          ),
          onChanged: (text) {
            // Any manual edit invalidates a previously-resolved selection
            // until the user picks a suggestion again.
            if (value != null && text != value!.address) onChanged(null);
          },
          validator: (_) => value == null
              ? 'Pick a suggested landmark to resolve a location'
              : null,
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220, maxWidth: 360),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final landmark in options)
                    ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(landmark.name),
                      onTap: () => onSelected(landmark),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
