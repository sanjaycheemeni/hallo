/// Same id for both people, whoever asks.
String pairIdOf(String a, String b) =>
    a.compareTo(b) <= 0 ? '${a}_$b' : '${b}_$a';