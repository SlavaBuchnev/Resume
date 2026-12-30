// Общие функции для слияния и приведения типов пользовательских настроек шаблонов.

#let type-name(t) = {
  if t == str { "string" }
  else if t == array { "array" }
  else if t == dictionary { "dictionary" }
  else if t == int { "integer" }
  else if t == float { "float" }
  else if t == bool { "boolean" }
  else if t == none { "none" }
  else if t == length { "length" }
  else if t == color { "color" }
  else if t == relative { "relative length" }
  else if t == ratio { "ratio" }
  else if t == fraction { "fraction" }
  else if t == type(auto) { "auto" }
  else { repr(t) }
}

// Преобразует строку вида "12pt", "1.5cm", "0.55em", "65%" в тип length/ratio.
#let parse-length(s) = {
  if type(s) == length or type(s) == relative or type(s) == ratio { return s }
  if type(s) != str {
    panic("Ожидалась строка с размером, получено " + type-name(type(s)))
  }
  let units = ("pt", "cm", "mm", "in", "em", "%")
  let unit = units.find(u => s.ends-with(u))
  if unit == none {
    panic("Невалидная единица измерения в '" + s + "'. Допустимые: pt, cm, mm, in, em, %")
  }
  let num = float(s.slice(0, s.len() - unit.len()))
  if unit == "pt" { num * 1pt }
  else if unit == "cm" { num * 1cm }
  else if unit == "mm" { num * 1mm }
  else if unit == "in" { num * 1in }
  else if unit == "em" { num * 1em }
  else if unit == "%" { num * 1% }
}

// Преобразует значение колонки grid: "auto", "1fr", "65%", "12pt" и т.п.
#let parse-grid-column(s) = {
  if s == auto or type(s) == fraction { s }
  else if type(s) == length or type(s) == relative or type(s) == ratio { s }
  else if s == "auto" { auto }
  else if s.ends-with("fr") { float(s.slice(0, s.len() - 2)) * 1fr }
  else { parse-length(s) }
}

// Преобразует hex-строку вида "#RRGGBB" или "#RGB" в color.
#let parse-color(s) = {
  if type(s) == color { return s }
  if type(s) != str {
    panic("Ожидалась строка с цветом, получено " + type-name(type(s)))
  }
  let hex = s.trim()
  if not hex.starts-with("#") {
    panic("Цвет должен быть в hex-формате (#RRGGBB), получено: " + s)
  }
  hex = hex.slice(1)
  if hex.len() == 3 {
    hex = hex.clusters().map(c => c + c).join()
  }
  if hex.len() != 6 or hex.match(regex("^[0-9a-fA-F]{6}$")) == none {
    panic("Невалидный hex-цвет: " + s)
  }
  let r = int(hex.slice(0, 2), base: 16)
  let g = int(hex.slice(2, 4), base: 16)
  let b = int(hex.slice(4, 6), base: 16)
  rgb(r, g, b)
}

// Рекурсивно приводит значения из YAML к типам Typst по шаблону значения.
// Используется для загрузки defaults.yaml без явной схемы в settings.typ.
#let infer-value(key: "", val) = {
  if val == none { none }
  else if type(val) == bool { val }
  else if type(val) == int or type(val) == float { val }
  else if type(val) == str {
    let s = val.trim()
    if s == "" { s }
    else if s == "true" { true }
    else if s == "false" { false }
    else if s == "auto" { auto }
    else if s.starts-with("#") { parse-color(s) }
    else if key == "grid-columns" or key == "columns" { parse-grid-column(s) }
    else {
      let units = ("pt", "cm", "mm", "in", "em", "%")
      let unit = units.find(u => s.ends-with(u))
      if unit != none { parse-length(s) } else { s }
    }
  }
  else if type(val) == array {
    val.map(v => infer-value(key: key, v))
  }
  else if type(val) == dictionary {
    let result = (:)
    for (k, v) in val { result.insert(k, infer-value(key: k, v)) }
    result
  }
  else { val }
}

// Рекурсивно заменяет в defaults значения из user.
#let merge-config(defaults, user) = {
  let result = defaults
  for key in user.keys() {
    if key not in defaults {
      panic("Неизвестная настройка: '" + key + "'. Допустимые: " + defaults.keys().join(", "))
    }
    let user-val = user.at(key)
    let default-val = defaults.at(key)
    if type(default-val) == dictionary and type(user-val) == dictionary {
      result.insert(key, merge-config(default-val, user-val))
    } else {
      result.insert(key, user-val)
    }
  }
  result
}

