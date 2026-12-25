// Every user-facing word dope-cv writes by itself, per language.
//
// Labels can be overridden one by one with setup(labels: (...)). In
// `salutation` and `subject`, {name} and {position} are replaced by the
// arguments of letter-opening.
//
// date-format uses the pattern syntax of datetime.display():
// https://typst.app/docs/reference/foundations/datetime/#format
// name-order is "given-first" or "family-first"; name-join is put between the
// names in plain text (footer, PDF metadata) and in the header when
// header.name-separator is "auto".

#let languages = (
  en: (
    labels: (
      resume: "Résumé",
      cover-letter: "Cover Letter",
      salutation: "Dear {name},",
      closing: "Sincerely,",
      subject: "Job Application for {position}",
      attachment: "Attached: Curriculum Vitae",
    ),
    date-format: "[month repr:long] [day], [year]",
    name-order: "given-first",
    name-join: " ",
  ),
  de: (
    labels: (
      resume: "Lebenslauf",
      cover-letter: "Anschreiben",
      salutation: "Sehr geehrte {name},",
      closing: "Mit freundlichen Grüßen",
      subject: "Bewerbung als {position}",
      attachment: "Anlage: Lebenslauf",
    ),
    date-format: "[day].[month].[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  el: (
    labels: (
      resume: "Βιογραφικό",
      cover-letter: "Συνοδευτική Επιστολή",
      salutation: "Αγαπητέ/ή {name},",
      closing: "Με εκτίμηση,",
      subject: "Αίτηση εργασίας για {position}",
      attachment: "Συνημμένο: Βιογραφικό",
    ),
    date-format: "[day]/[month]/[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  es: (
    labels: (
      resume: "Currículum",
      cover-letter: "Carta de Presentación",
      salutation: "Estimado/a {name}:",
      closing: "Atentamente,",
      subject: "Solicitud de empleo para {position}",
      attachment: "Adjunto: Currículum Vitae",
    ),
    date-format: "[day]/[month]/[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  fr: (
    labels: (
      resume: "Curriculum Vitae",
      cover-letter: "Lettre de motivation",
      salutation: "{name},",
      closing: "Veuillez agréer mes salutations distinguées,",
      subject: "Candidature au poste de {position}",
      attachment: "Pièce jointe : Curriculum Vitae",
    ),
    date-format: "[day]/[month]/[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  it: (
    labels: (
      resume: "Curriculum",
      cover-letter: "Lettera di presentazione",
      salutation: "Egregio/a {name},",
      closing: "Cordiali saluti,",
      subject: "Domanda di lavoro per {position}",
      attachment: "Allegato: Curriculum Vitae",
    ),
    date-format: "[day]/[month]/[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  ja: (
    labels: (
      resume: "履歴書",
      cover-letter: "送付状",
      salutation: "{name}様",
      closing: "敬具",
      subject: "{position}職への応募",
      attachment: "添付書類：履歴書",
    ),
    date-format: "[year]年[month]月[day]日",
    name-order: "family-first",
    name-join: "",
  ),
  nl: (
    labels: (
      resume: "CV",
      cover-letter: "Sollicitatiebrief",
      salutation: "Geachte {name},",
      closing: "Met vriendelijke groet,",
      subject: "Sollicitatie voor {position}",
      attachment: "Bijlage: Curriculum Vitae",
    ),
    date-format: "[day]-[month]-[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  pt: (
    labels: (
      resume: "Currículo",
      cover-letter: "Carta de Apresentação",
      salutation: "Caro(a) {name},",
      closing: "Atenciosamente,",
      subject: "Candidatura a emprego para {position}",
      attachment: "Em anexo: Currículo",
    ),
    date-format: "[day]/[month]/[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  ru: (
    labels: (
      resume: "Резюме",
      cover-letter: "Сопроводительное письмо",
      salutation: "Уважаемый(ая) {name},",
      closing: "С уважением,",
      subject: "Заявление о приеме на работу: {position}",
      attachment: "Приложение: Резюме",
    ),
    date-format: "[day].[month].[year]",
    name-order: "given-first",
    name-join: " ",
  ),
  sv: (
    labels: (
      resume: "CV",
      cover-letter: "Personligt brev",
      salutation: "Bästa {name},",
      closing: "Med vänlig hälsning,",
      subject: "Ansökan till {position}",
      attachment: "Bifogat: Curriculum Vitae",
    ),
    date-format: "[year]-[month]-[day]",
    name-order: "given-first",
    name-join: " ",
  ),
  zh: (
    labels: (
      resume: "简历",
      cover-letter: "求职信",
      salutation: "尊敬的{name}：",
      closing: "此致敬礼",
      subject: "职位申请：{position}",
      attachment: "附件：简历",
    ),
    date-format: "[year]年[month]月[day]日",
    name-order: "family-first",
    name-join: "",
  ),
)

/// Codes used by modern-cv that are not ISO 639-1, mapped to the right code.
#let legacy-codes = (gr: "el", sp: "es")

#let label-names = languages.en.labels.keys()

/// Formats a datetime for the language; text is passed through unchanged.
#let format-date(date, language) = {
  if type(date) == datetime { date.display(languages.at(language).date-format) } else { date }
}

/// The full name as plain text, in the language's order.
#let full-name(first-name, last-name, language) = {
  let lang = languages.at(language)
  let (a, b) = if lang.name-order == "family-first" { (last-name, first-name) } else { (first-name, last-name) }
  a + lang.name-join + b
}
