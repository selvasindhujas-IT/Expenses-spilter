import 'package:flutter/material.dart';

IconData getGroupIcon(String groupName) {
  groupName = groupName.toLowerCase();

  if (groupName.contains('family') ||
      groupName.contains('friends') ||
      groupName.contains('college') ||
      groupName.contains('school') ||
      groupName.contains('class')) {
    return Icons.group;
  } else if (groupName.contains('work') ||
      groupName.contains('office') ||
      groupName.contains('business') ||
      groupName.contains('team') ||
      groupName.contains('project')) {
    return Icons.work;
  } else if (groupName.contains('trip') ||
      groupName.contains('travel') ||
      groupName.contains('vacation') ||
      groupName.contains('holiday') ||
      groupName.contains('tour') ||
      groupName.contains('goa')) {
    return Icons.flight_takeoff;
  } else if (groupName.contains('food') ||
      groupName.contains('lunch') ||
      groupName.contains('dinner') ||
      groupName.contains('party') ||
      groupName.contains('birthday')) {
    return Icons.restaurant;
  } else if (groupName.contains('home') ||
      groupName.contains('relatives') ||
      groupName.contains('parents')) {
    return Icons.home;
  } else if (groupName.contains('money') ||
      groupName.contains('budget') ||
      groupName.contains('expense') ||
      groupName.contains('split') ||
      groupName.contains('bank')) {
    return Icons.attach_money;
  } else if (groupName.contains('game') ||
      groupName.contains('sports') ||
      groupName.contains('cricket') ||
      groupName.contains('football') ||
      groupName.contains('team')) {
    return Icons.sports_soccer;
  } else if (groupName.contains('study') ||
      groupName.contains('course') ||
      groupName.contains('subject') ||
      groupName.contains('exam') ||
      groupName.contains('notes')) {
    return Icons.school;
  } else if (groupName.contains('movie') ||
      groupName.contains('netflix') ||
      groupName.contains('cinema') ||
      groupName.contains('series')) {
    return Icons.movie;
  } else {
    return Icons.chat;
  }
}
