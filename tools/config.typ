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

// Преобразует строку "true"/"false" или boolean в boolean.
#let parse-bool(s) = {
  if type(s) == bool { return s }
  if s == "true" { true }
  else if s == "false" { false }
  else { panic("Ожидалось true/false, получено: " + repr(s)) }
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

// Рекурсивно приводит значения конфига к типам из схемы defaults.
#let coerce-config(config, schema) = {
  let result = (:)
  for key in config.keys() {
    let schema-val = schema.at(key)
    let user-val = config.at(key)
    if type(schema-val) == dictionary {
      result.insert(key, coerce-config(user-val, schema-val))
    } else if type(schema-val) == array {
      let coerced-array = if schema-val.len() == 0 {
        user-val
      } else {
        let elem-type = type(schema-val.at(0))
        user-val.map(v => {
          if elem-type == length or elem-type == relative or elem-type == ratio { parse-length(v) }
          else if elem-type == color { parse-color(v) }
          else if elem-type == type(auto) or elem-type == fraction { parse-grid-column(v) }
          else { v }
        })
      }
      result.insert(key, coerced-array)
    } else {
      let schema-type = type(schema-val)
      let coerced = if schema-type == length or schema-type == relative or schema-type == ratio { parse-length(user-val) }
        else if schema-type == color { parse-color(user-val) }
        else if schema-type == bool { parse-bool(user-val) }
        else { user-val }
      result.insert(key, coerced)
    }
  }
  result
}
