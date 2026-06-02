class Player {
  final int? id;
  final String name;
  final String position;
  final String team;

  Player({
    this.id,
    required this.name,
    required this.position,
    required this.team,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'position': position,
      'team': team,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      name: map['name'],
      position: map['position'],
      team: map['team'],
    );
  }
}
