import '../locale_data.dart';

Cardinal cardinal0(PluralDigits digits) {
  return Cardinal.other;
}

Cardinal cardinal1(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal2(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal3(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [0, 0]) ||
      digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal4(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 0])) {
    return Cardinal.zero;
  }
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 100, const [3, 10])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.n, 100, const [11, 99])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal5(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [1, 1]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal6(PluralDigits digits) {
  if (digits.matches(Operand.n, 10, const [1, 1]) &&
      !digits.matches(Operand.n, 100, const [11, 11])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 10, const [2, 4]) &&
      !digits.matches(Operand.n, 100, const [12, 14])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.n, 10, const [0, 0]) ||
      digits.matches(Operand.n, 10, const [5, 9]) ||
      digits.matches(Operand.n, 100, const [11, 14])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal7(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 0])) {
    return Cardinal.zero;
  }
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal8(PluralDigits digits) {
  if (digits.matches(Operand.n, 10, const [1, 1]) &&
      !digits.matches(Operand.n, 100, const [11, 11, 71, 71, 91, 91])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 10, const [2, 2]) &&
      !digits.matches(Operand.n, 100, const [12, 12, 72, 72, 92, 92])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 10, const [3, 4, 9, 9]) &&
      !digits.matches(Operand.n, 100, const [10, 19, 70, 79, 90, 99])) {
    return Cardinal.few;
  }
  if (!digits.matches(Operand.n, 0, const [0, 0]) &&
      digits.matches(Operand.n, 1000000, const [0, 0])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal9(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [1, 1]) &&
          !digits.matches(Operand.i, 100, const [11, 11]) ||
      digits.matches(Operand.f, 10, const [1, 1]) &&
          !digits.matches(Operand.f, 100, const [11, 11])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [2, 4]) &&
          !digits.matches(Operand.i, 100, const [12, 14]) ||
      digits.matches(Operand.f, 10, const [2, 4]) &&
          !digits.matches(Operand.f, 100, const [12, 14])) {
    return Cardinal.few;
  }
  return Cardinal.other;
}

Cardinal cardinal10(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [1, 1]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.e, 0, const [0, 0]) &&
          !digits.matches(Operand.i, 0, const [0, 0]) &&
          digits.matches(Operand.i, 1000000, const [0, 0]) &&
          digits.matches(Operand.v, 0, const [0, 0]) ||
      !digits.matches(Operand.e, 0, const [0, 5])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal11(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 0, const [1, 1, 2, 2, 3, 3]) ||
      digits.matches(Operand.v, 0, const [0, 0]) &&
          !digits.matches(Operand.i, 10, const [4, 4, 6, 6, 9, 9]) ||
      !digits.matches(Operand.v, 0, const [0, 0]) &&
          !digits.matches(Operand.f, 10, const [4, 4, 6, 6, 9, 9])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal12(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [1, 1]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.i, 0, const [2, 4]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.few;
  }
  if (!digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal13(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 0])) {
    return Cardinal.zero;
  }
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 0, const [3, 3])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.n, 0, const [6, 6])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal14(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1]) ||
      !digits.matches(Operand.t, 0, const [0, 0]) &&
          digits.matches(Operand.i, 0, const [0, 0, 1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal15(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 100, const [1, 1]) ||
      digits.matches(Operand.f, 100, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 100, const [2, 2]) ||
      digits.matches(Operand.f, 100, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 100, const [3, 4]) ||
      digits.matches(Operand.f, 100, const [3, 4])) {
    return Cardinal.few;
  }
  return Cardinal.other;
}

Cardinal cardinal16(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.e, 0, const [0, 0]) &&
          !digits.matches(Operand.i, 0, const [0, 0]) &&
          digits.matches(Operand.i, 1000000, const [0, 0]) &&
          digits.matches(Operand.v, 0, const [0, 0]) ||
      !digits.matches(Operand.e, 0, const [0, 5])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal17(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [0, 0, 1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal18(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [0, 0, 1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.e, 0, const [0, 0]) &&
          !digits.matches(Operand.i, 0, const [0, 0]) &&
          digits.matches(Operand.i, 1000000, const [0, 0]) &&
          digits.matches(Operand.v, 0, const [0, 0]) ||
      !digits.matches(Operand.e, 0, const [0, 5])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal19(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 0, const [3, 6])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.n, 0, const [7, 10])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal20(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1, 11, 11])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2, 12, 12])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 0, const [3, 10, 13, 19])) {
    return Cardinal.few;
  }
  return Cardinal.other;
}

Cardinal cardinal21(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 10, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 10, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 100, const [
        0,
        0,
        20,
        20,
        40,
        40,
        60,
        60,
        80,
        80,
      ])) {
    return Cardinal.few;
  }
  if (!digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal22(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [1, 1]) &&
          digits.matches(Operand.v, 0, const [0, 0]) ||
      digits.matches(Operand.i, 0, const [0, 0]) &&
          !digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.i, 0, const [2, 2]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.two;
  }
  return Cardinal.other;
}

Cardinal cardinal23(PluralDigits digits) {
  if (digits.matches(Operand.t, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [1, 1]) &&
          !digits.matches(Operand.i, 100, const [11, 11]) ||
      digits.matches(Operand.t, 10, const [1, 1]) &&
          !digits.matches(Operand.t, 100, const [11, 11])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal24(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2])) {
    return Cardinal.two;
  }
  return Cardinal.other;
}

Cardinal cardinal25(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 0])) {
    return Cardinal.zero;
  }
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 100, const [
        2,
        2,
        22,
        22,
        42,
        42,
        62,
        62,
        82,
        82,
      ]) ||
      digits.matches(Operand.n, 1000, const [0, 0]) &&
          digits.matches(Operand.n, 100000, const [
            1000,
            20000,
            40000,
            40000,
            60000,
            60000,
            80000,
            80000,
          ]) ||
      !digits.matches(Operand.n, 0, const [0, 0]) &&
          digits.matches(Operand.n, 1000000, const [100000, 100000])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 100, const [
    3,
    3,
    23,
    23,
    43,
    43,
    63,
    63,
    83,
    83,
  ])) {
    return Cardinal.few;
  }
  if (!digits.matches(Operand.n, 0, const [1, 1]) &&
      digits.matches(Operand.n, 100, const [
        1,
        1,
        21,
        21,
        41,
        41,
        61,
        61,
        81,
        81,
      ])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal26(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 0])) {
    return Cardinal.zero;
  }
  if (digits.matches(Operand.i, 0, const [0, 0, 1, 1]) &&
      !digits.matches(Operand.n, 0, const [0, 0])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal27(PluralDigits digits) {
  if (digits.matches(Operand.n, 10, const [1, 1]) &&
      !digits.matches(Operand.n, 100, const [11, 19])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 10, const [2, 9]) &&
      !digits.matches(Operand.n, 100, const [11, 19])) {
    return Cardinal.few;
  }
  if (!digits.matches(Operand.f, 0, const [0, 0])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal28(PluralDigits digits) {
  if (digits.matches(Operand.n, 10, const [0, 0]) ||
      digits.matches(Operand.n, 100, const [11, 19]) ||
      digits.matches(Operand.v, 0, const [2, 2]) &&
          digits.matches(Operand.f, 100, const [11, 19])) {
    return Cardinal.zero;
  }
  if (digits.matches(Operand.n, 10, const [1, 1]) &&
          !digits.matches(Operand.n, 100, const [11, 11]) ||
      digits.matches(Operand.v, 0, const [2, 2]) &&
          digits.matches(Operand.f, 10, const [1, 1]) &&
          !digits.matches(Operand.f, 100, const [11, 11]) ||
      !digits.matches(Operand.v, 0, const [2, 2]) &&
          digits.matches(Operand.f, 10, const [1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal29(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [1, 1]) &&
          !digits.matches(Operand.i, 100, const [11, 11]) ||
      digits.matches(Operand.f, 10, const [1, 1]) &&
          !digits.matches(Operand.f, 100, const [11, 11])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal30(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.n, 0, const [0, 0]) ||
      digits.matches(Operand.n, 100, const [3, 10])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.n, 100, const [11, 19])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal31(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [1, 1]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 10, const [2, 4]) &&
      !digits.matches(Operand.i, 100, const [12, 14])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          !digits.matches(Operand.i, 0, const [1, 1]) &&
          digits.matches(Operand.i, 10, const [0, 1]) ||
      digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [5, 9]) ||
      digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 100, const [12, 14])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal32(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [0, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.e, 0, const [0, 0]) &&
          !digits.matches(Operand.i, 0, const [0, 0]) &&
          digits.matches(Operand.i, 1000000, const [0, 0]) &&
          digits.matches(Operand.v, 0, const [0, 0]) ||
      !digits.matches(Operand.e, 0, const [0, 5])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal33(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [1, 1]) &&
      digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.one;
  }
  if (!digits.matches(Operand.v, 0, const [0, 0]) ||
      digits.matches(Operand.n, 0, const [0, 0]) ||
      !digits.matches(Operand.n, 0, const [1, 1]) &&
          digits.matches(Operand.n, 100, const [1, 19])) {
    return Cardinal.few;
  }
  return Cardinal.other;
}

Cardinal cardinal34(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 10, const [1, 1]) &&
      !digits.matches(Operand.i, 100, const [11, 11])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 10, const [2, 4]) &&
      !digits.matches(Operand.i, 100, const [12, 14])) {
    return Cardinal.few;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [0, 0]) ||
      digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 10, const [5, 9]) ||
      digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 100, const [11, 14])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal35(PluralDigits digits) {
  if (digits.matches(Operand.n, 10, const [1, 1]) &&
      !digits.matches(Operand.n, 100, const [11, 11])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 2])) {
    return Cardinal.two;
  }
  if (!digits.matches(Operand.n, 0, const [2, 2]) &&
      digits.matches(Operand.n, 10, const [2, 9]) &&
      !digits.matches(Operand.n, 100, const [11, 19])) {
    return Cardinal.few;
  }
  if (!digits.matches(Operand.f, 0, const [0, 0])) {
    return Cardinal.many;
  }
  return Cardinal.other;
}

Cardinal cardinal36(PluralDigits digits) {
  if (digits.matches(Operand.i, 0, const [0, 0]) ||
      digits.matches(Operand.n, 0, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.n, 0, const [2, 10])) {
    return Cardinal.few;
  }
  return Cardinal.other;
}

Cardinal cardinal37(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 0, 1, 1]) ||
      digits.matches(Operand.i, 0, const [0, 0]) &&
          digits.matches(Operand.f, 0, const [1, 1])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}

Cardinal cardinal38(PluralDigits digits) {
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 100, const [1, 1])) {
    return Cardinal.one;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
      digits.matches(Operand.i, 100, const [2, 2])) {
    return Cardinal.two;
  }
  if (digits.matches(Operand.v, 0, const [0, 0]) &&
          digits.matches(Operand.i, 100, const [3, 4]) ||
      !digits.matches(Operand.v, 0, const [0, 0])) {
    return Cardinal.few;
  }
  return Cardinal.other;
}

Cardinal cardinal39(PluralDigits digits) {
  if (digits.matches(Operand.n, 0, const [0, 1]) ||
      digits.matches(Operand.n, 0, const [11, 99])) {
    return Cardinal.one;
  }
  return Cardinal.other;
}
