String arabicDigits(int number) {
  const digits = '٠١٢٣٤٥٦٧٨٩';

  return number
      .toString()
      .split('')
      .map((character) => digits[int.parse(character)])
      .join();
}
