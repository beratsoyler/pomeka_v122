class HelpArticle {
  final String id;
  final String title;
  final String quickSummary;
  final List<String> howToUse;
  final List<InputHelp> inputs;
  final ExampleScenario? exampleScenario;
  final List<String> assumptions;
  final EngineerDetails? engineerDetails;

  const HelpArticle({
    required this.id,
    required this.title,
    required this.quickSummary,
    required this.howToUse,
    required this.inputs,
    this.exampleScenario,
    required this.assumptions,
    this.engineerDetails,
  });
}

class InputHelp {
  final String fieldKey;
  final String title;
  final String description;
  final String unit;
  final String typicalRange;
  final String exampleValue;
  final String whereToFind;

  const InputHelp({
    required this.fieldKey,
    required this.title,
    required this.description,
    required this.unit,
    required this.typicalRange,
    required this.exampleValue,
    required this.whereToFind,
  });
}

class ExampleScenario {
  final Map<String, String> inputs;
  final String resultSummary;

  const ExampleScenario({
    required this.inputs,
    required this.resultSummary,
  });
}

class EngineerDetails {
  final String formulaText;
  final Map<String, String>? constants;
  final List<String>? tableData; // Markdown or simple text list for now

  const EngineerDetails({
    required this.formulaText,
    this.constants,
    this.tableData,
  });
}
