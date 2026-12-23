/// What splits the columns of a CSV file. The format is named after the comma,
/// but a spreadsheet in French or in German writes semicolons.
enum CsvSeparator {
  comma(','),
  semicolon(';'),
  tab('\t'),
  verticalBar('|');

  const CsvSeparator(this.character);

  final String character;
}
