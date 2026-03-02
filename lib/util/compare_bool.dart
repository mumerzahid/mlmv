extension BoolCompare on bool {
  int compareTo(bool other) => this == other
      ? 0
      : this
          ? 1
          : -1;
}
