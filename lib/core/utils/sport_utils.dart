import 'package:flutter/material.dart';

/// Returns the Material icon for a given sport name.
IconData sportIcon(String sport) {
  switch (sport.toLowerCase()) {
    case 'cricket':
      return Icons.sports_cricket;
    case 'football':
      return Icons.sports_soccer;
    case 'badminton':
      return Icons.sports_tennis;
    case 'squash':
      return Icons.sports_tennis;
    case 'basketball':
      return Icons.sports_basketball;
    case 'volleyball':
      return Icons.sports_volleyball;
    case 'padel':
      return Icons.sports_tennis;
    default:
      return Icons.sports;
  }
}

/// Returns the Material icon for a court surface type.
IconData surfaceIcon(String surface) {
  switch (surface.toLowerCase()) {
    case 'grass':
      return Icons.grass_rounded;
    case 'hardwood':
      return Icons.space_dashboard_rounded;
    case 'concrete':
      return Icons.square_rounded;
    case 'clay':
      return Icons.layers_rounded;
    default:
      return Icons.grid_on_rounded; // artificial turf / default
  }
}
