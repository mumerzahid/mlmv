import 'dart:math';
import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:quiver/iterables.dart';

const firstNames = [
  "John",
  "Peter",
  "Edward",
  "Tim",
  "Rachel",
  "Freida",
  "Mock",
  "Bella",
  "Chris",
  "Luka",
];

const lastNames = [
  "Adams",
  "Roberts",
  "Tipper",
  "Rod",
  "Appleby",
  "Uppidy",
  "McTest",
];

const tags = [
  "Accessibility",
  "Advocacy",
  "Arts",
  "Asperger's",
  "Blind",
  "Disability Rights",
  "Dyspraxia",
  "ESOL",
  "Exercise and Sport",
  "Hearing Loss",
  "Hiking/Outdoors",
  "Learning Difficulties",
  "Mental Health",
  "Mobility",
  "Mentoring",
  "Neuromuscular",
  "Parent",
  "Study",
  "Te ao Māori",
  "Women's Rights",
];

// final colors = RandomColor.getColor(options);
final random = Random();

String randomName() {
  var firstName = firstNames[random.nextInt(firstNames.length)];
  var lastName = lastNames[random.nextInt(lastNames.length)];
  return "$firstName $lastName";
}

Color randomColor(int? seed, {Brightness brightness = Brightness.light}) {
  final random = Random(seed);
  return HSLColor.fromAHSL(
    1,
    random.nextDouble() * 360,
    .8,
    brightness == Brightness.light ? .45 : .7,
  ).toColor();
}

User randomUser() {
  return User(
    uuid: const UserId("MOCKUUID"),
    name: firstNames[random.nextInt(firstNames.length)],
    is_verified: random.nextBool(),
    is_supporter: true,
    bio: "",
    location: null,
    tags: [],
  );
}

List<String> randomTags(int maxTags) => range(random.nextInt(maxTags))
    .map((e) => tags[random.nextInt(tags.length)])
    .toList();
