param(
  [string] $CatalogPath = 'next/apps/quiz_app/assets/study/catalog.json',
  [switch] $ReplaceGeneratedTopics
)

$ErrorActionPreference = 'Stop'

function New-TopicModule {
  param(
    [string] $Id,
    [string] $Title,
    [string] $Description,
    [string] $Category,
    [string] $Article,
    [string[]] $Objectives,
    [array] $Candidates
  )

  if ($Candidates.Count -lt 50) {
    throw "$Id needs 50 sourced prompts; found $($Candidates.Count)."
  }
  $selected = @($Candidates | Select-Object -First 50)
  $questions = @()
  $sources = @()
  for ($index = 0; $index -lt $selected.Count; $index++) {
    $candidate = $selected[$index]
    $source = @($candidate.module.sources | Where-Object id -eq 'main')[0]
    if ($null -eq $source -or [string]::IsNullOrWhiteSpace($source.url)) {
      throw "Missing main source for $($candidate.module.id)."
    }
    $sourceId = "item-$('{0:D2}' -f ($index + 1))"
    $sources += [ordered]@{
      id = $sourceId
      title = "$($candidate.module.title) — $($source.title)"
      url = $source.url
    }
    $questions += [ordered]@{
      id = "$Id-$('{0:D3}' -f ($index + 1))"
      type = 'choice'
      text = $candidate.question.text
      options = @($candidate.question.options)
      correct_answer = [int] $candidate.question.correct_answer
      explanation = $candidate.question.explanation
      source_refs = @($sourceId)
    }
  }
  return [ordered]@{
    id = $Id
    title = $Title
    description = $Description
    category = $Category
    reading_minutes_estimate = 10
    objectives = $Objectives
    source_quiz_ids = @()
    article_markdown = $Article
    sources = $sources
    questions = $questions
  }
}

function Get-ArticleFact {
  param([string] $Article, [string] $Heading)
  $match = [regex]::Match($Article, "## $([regex]::Escape($Heading))\s*(.+?)(?=\s*##|$)", 'Singleline')
  $value = if ($match.Success) { $match.Groups[1].Value } else { $Article }
  $value = $value -replace '!\[[^\]]*\]\([^)]*\)', ''
  $value = $value -replace '[*_`#]', ''
  $value = $value -replace '(?m)^\s*-\s*', ', '
  $value = $value -replace '\s+', ' '
  $value = $value -replace '^,\s*', ''
  $value = $value -replace '\s+,', ','
  return $value.Trim()
}

function Get-ComparisonGroup {
  param([object] $Module, [string] $Kind)
  $text = "$($Module.description) $($Module.article_markdown)".ToLowerInvariant()
  switch ($Kind) {
    'cocktail' {
      foreach ($spirit in @('джин', 'ром', 'виски', 'водк', 'текил', 'бренди', 'коньяк')) {
        if ($text.Contains($spirit)) { return "cocktail:$spirit" }
      }
      return 'cocktail:other'
    }
    'drink' {
      if ($text -match 'кофе|эспрессо') { return 'drink:coffee' }
      if ($text -match 'чай|мате') { return 'drink:tea' }
      if ($text -match 'йогурт|молоко|сливк') { return 'drink:dairy' }
      if ($text -match 'пиво|вино|ром|ликёр|бренди|виски|джин|текил|саке|просекко|портвейн|херес|бурбон|сидр') { return 'drink:alcohol' }
      return 'drink:non-alcoholic'
    }
    'sport' { return "sport:$((($Module.description -split ' · ')[-1]).ToLowerInvariant())" }
    'plant' {
      foreach ($form in @('орхиде', 'пальм', 'сосна', 'араукар', 'кипарис', 'саговник', 'непентес', 'ель')) {
        if ($text.Contains($form)) { return "plant:$form" }
      }
      return 'plant:other'
    }
    'dish' { return "dish:$((($Module.description -split ' · ')[-1]).ToLowerInvariant())" }
    default { return 'general' }
  }
}

function New-ContextModule {
  param(
    [string] $Id,
    [string] $Title,
    [string] $Description,
    [string] $Category,
    [string] $Article,
    [string[]] $Objectives,
    [array] $Modules,
    [string] $Heading,
    [string] $Lead,
    [string] $GroupKind,
    [string] $FactPrefix = '',
    [string] $Subject = 'объект'
  )
  $selected = @($Modules | Select-Object -First 50)
  if ($selected.Count -lt 50) { throw "$Id needs 50 modules; found $($selected.Count)." }
  $questions = @()
  $sources = @()
  for ($index = 0; $index -lt $selected.Count; $index++) {
    $module = $selected[$index]
    $source = @($module.sources | Where-Object id -eq 'main')[0]
    if ($null -eq $source -or [string]::IsNullOrWhiteSpace($source.url)) {
      throw "Missing main source for $($module.id)."
    }
    $fact = Get-ArticleFact -Article $module.article_markdown -Heading $Heading
    if ($fact.Length -gt 350) { $fact = $fact.Substring(0, 350).TrimEnd() + '…' }
    $reference = switch ($Subject) {
      'блюдо' { 'Его' }
      'растение' { 'У растения' }
      'спортсмен' { 'Этот спортсмен' }
      default { "этот $Subject" }
    }
    $fact = [regex]::Replace(
      $fact,
      [regex]::Escape($module.title),
      $reference,
      [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
    )
    if ($FactPrefix) { $fact = "$FactPrefix$fact" }
    $group = Get-ComparisonGroup -Module $module -Kind $GroupKind
    $similar = @($selected | Where-Object { (Get-ComparisonGroup -Module $_ -Kind $GroupKind) -eq $group -and $_.id -ne $module.id })
    if ($similar.Count -lt 3) { $similar = @($selected | Where-Object { $_.id -ne $module.id }) }
    $alternativeTitles = @(
      for ($offset = 0; $offset -lt $similar.Count; $offset++) {
        $similar[($index + $offset) % $similar.Count].title
      }
    ) | Select-Object -Unique
    if ($alternativeTitles.Count -lt 3) {
      $alternativeTitles += @(
        $selected |
          Where-Object { $_.id -ne $module.id -and $_.title -notin $alternativeTitles } |
          ForEach-Object title
      )
    }
    $answers = @($module.title) + @($alternativeTitles | Select-Object -First 3)
    $correct = $index % 4
    $options = @($answers)
    $options[0] = $answers[$correct]
    $options[$correct] = $module.title
    $text = switch ($index % 3) {
      0 { "$Lead «$fact»" }
      1 { "Прочитайте карточку: «$fact» Какое название подходит?" }
      default { "Выберите объект по описанию: «$fact»" }
    }
    $sourceId = "item-$('{0:D2}' -f ($index + 1))"
    $sources += [ordered]@{ id = $sourceId; title = "$($module.title) — $($source.title)"; url = $source.url }
    $questions += [ordered]@{
      id = "$Id-$('{0:D3}' -f ($index + 1))"
      type = 'choice'
      text = $text
      options = $options
      correct_answer = $correct
      explanation = "$($module.title). $fact"
      source_refs = @($sourceId)
    }
  }
  return [ordered]@{
    id = $Id; title = $Title; description = $Description; category = $Category
    reading_minutes_estimate = 12; objectives = $Objectives; source_quiz_ids = @()
    article_markdown = $Article; sources = $sources; questions = $questions
  }
}

$raw = Get-Content -LiteralPath $CatalogPath -Raw
if ($ReplaceGeneratedTopics) {
  $raw = [regex]::Replace(
    $raw,
    ',\r?\n    \{\r?\n      "id": "study-cocktails-classics"(?s:.*)\r?\n  \]\r?\n\}\s*$',
    "`r`n  ]`r`n}"
  )
}
$catalog = $raw | ConvertFrom-Json -Depth 100
$existing = @($catalog.modules.id)

function Get-FirstQuestionsForCategory([string] $Category) {
  @(
    $catalog.modules |
      Where-Object { $_.category -eq $Category -and $_.id -notlike 'study-*' } |
      Sort-Object title |
      ForEach-Object {
        $module = $_
        $module.questions |
          Where-Object {
            @($_.options).Count -eq 4 -and
            @($_.options | Select-Object -Unique).Count -eq 4 -and
            $_.correct_answer -ge 0 -and $_.correct_answer -lt 4
          } |
          Select-Object -First 1 |
          ForEach-Object { [pscustomobject]@{ module = $module; question = $_ } }
      }
  )
}

$definitions = @(
  [ordered]@{
    id = 'study-cocktails-classics'
    title = 'Классические коктейли: строим вкус, а не зубрим названия'
    description = 'Пятьдесят рецептов и приёмов IBA: основа, баланс, подача и происхождение.'
    category = 'Коктейли'
    objectives = @(
      'Отличать крепкую основу, модификатор и безалкогольную часть коктейля',
      'Читать пропорции как способ управлять балансом вкуса',
      'Соотносить способ приготовления с текстурой и подачей'
    )
    article = @'
# Классические коктейли: логика рецепта

Коктейль удобно читать не как список жидкостей, а как конструкцию. У многих рецептов есть **основа** с характером напитка, **модификатор** для сладости, горечи или аромата и компонент, который меняет плотность или освежает вкус. Поэтому похожая посуда ещё не делает два напитка одинаковыми.

## Четыре вопроса к рецепту

1. Какая спиртовая или безалкогольная основа задаёт характер?
2. Что уравновешивает сладкое, кислое и горькое?
3. Рецепт нужно взболтать или перемешать?
4. Зачем нужна конкретная подача и гарнир?

Взбалтывание обычно объединяет соки, сиропы, сливочные и яичные компоненты с воздухом и льдом. Перемешивание сохраняет прозрачность спиртовых смесей. Это не абсолютный закон для каждого рецепта, а полезная подсказка, которую затем сверяют с официальной картой напитка.

## Как тренироваться

Сначала угадайте один признак: пропорцию, технику, основу или подачу. После ответа прочитайте объяснение и назовите вслух, какой элемент рецепта был решающим. Не используйте тест как руководство к употреблению алкоголя: возрастные правила, здоровье и безопасность всегда важнее коллекции названий.
'@
    candidates = Get-FirstQuestionsForCategory 'Коктейли'
  }
  [ordered]@{
    id = 'study-drinks-world'
    title = 'Напитки мира: от чая до кофе и сезонных смесей'
    description = 'Пятьдесят напитков и способов приготовления: происхождение, основа, температура и традиция.'
    category = 'Напитки'
    objectives = @(
      'Различать настой, отвар, ферментацию и смешивание',
      'Связывать напиток с его культурным и климатическим контекстом',
      'Читать рецепт критически и замечать роль температуры, времени и подачи'
    )
    article = @'
# Напитки мира: техника и контекст

Одинаковое слово «напиток» скрывает разные процессы. Чай заваривают, кофе экстрагируют водой, лимонад смешивают, а некоторые традиционные рецепты строятся на ферментации. В тесте полезнее запоминать не один экзотический термин, а связку **основа → техника → подача → место**.

## Как не путать рецепты

Сначала найдите главный продукт: чайный лист, кофе, фрукт, зерно или молочную основу. Затем спросите, что меняет его характер: температура, специи, лёд, газирование или время. Наконец, проверьте, является ли название общим типом напитка или конкретным рецептом.

Названия могут иметь разные местные варианты. Карточки ниже описывают конкретную указанную версию рецепта и ссылаются на её источник, поэтому не стоит переносить одну пропорцию на все семейства напитков.
'@
    candidates = Get-FirstQuestionsForCategory 'Напитки'
  }
  [ordered]@{
    id = 'study-rare-plants'
    title = 'Редкие растения: формы, места обитания и сохранение'
    description = 'Пятьдесят видов, через которые видно, почему охрана растений начинается с точного названия и среды.'
    category = 'Редкие растения'
    objectives = @(
      'Замечать признаки, по которым различают редкие растения',
      'Связывать вид с местом обитания без романтизации редкости',
      'Понимать, почему латинское название помогает проверить сведения о виде'
    )
    article = @'
# Редкие растения: смотреть на среду, а не на сенсацию

Редкость растения почти никогда не объясняется одним «необычным видом». На численность влияют площадь подходящей среды, размножение, сбор, инвазивные виды, пожары и изменение климата. Поэтому хорошая карточка вида даёт три опоры: **научное название**, **признак** и **место обитания**.

## Как отвечать осмысленно

Латинское имя позволяет отличить похожие народные названия. Внешний признак помогает распознать растение на изображении, но его одного недостаточно для определения. География подсказывает, почему сохранение вида связано с конкретным лесом, островом или пустыней.

Вопросы не заменяют определитель и не предлагают собирать растения в природе. Если вид встречается в дикой природе, наблюдайте его там, где это разрешено, и не берите образцы.
'@
    candidates = Get-FirstQuestionsForCategory 'Редкие растения'
  }
  [ordered]@{
    id = 'study-world-dishes'
    title = 'Блюда мира: маршрут по вкусам и контекстам'
    description = 'Пятьдесят блюд разных регионов: ингредиенты, техника и культурный контекст вместо стереотипов.'
    category = 'Блюда мира'
    objectives = @(
      'Связывать блюдо с регионом, не сводя кухню страны к одному рецепту',
      'Распознавать роль главного ингредиента и техники приготовления',
      'Отделять происхождение блюда от современных вариантов и подач'
    )
    article = @'
# Блюда мира: география на тарелке

Один известный рецепт не описывает кухню целой страны. Он связан с сезоном, продуктами, миграцией, рынками и домашними привычками. Поэтому в этой тренировке блюдо — это повод увидеть сочетание **места, продукта, техники и истории**, а не выучить набор «национальных символов».

## Как искать опору в вопросе

Начните с техники: тесто варят, запекают, ферментируют, тушат или готовят на пару. Затем найдите главный продукт и характерную приправу. Только после этого переходите к региону. Такой порядок помогает, когда одно блюдо существует в нескольких странах или имеет варианты с похожими именами.

Рецепты здесь описывают конкретные карточки каталога. В домашней кухне ингредиенты и пропорции часто меняются: это нормальная часть традиции, а не ошибка.
'@
    candidates = Get-FirstQuestionsForCategory 'Блюда мира'
  }
)
$definitions = @()

$sports = @(
  $catalog.modules |
    Where-Object { $_.id -like 'sport-athlete-*' -and $_.article_markdown -match 'Главное достижение' } |
    Sort-Object title
)
$dishes = @(
  $catalog.modules |
    Where-Object { $_.category -eq 'Блюда мира' -and $_.id -notlike 'study-*' } |
    Sort-Object title
)
$cocktails = @(
  $catalog.modules |
    Where-Object { $_.category -eq 'Коктейли' -and $_.id -notlike 'study-*' } |
    Sort-Object title
)
$drinks = @(
  $catalog.modules |
    Where-Object { $_.category -eq 'Напитки' -and $_.id -notlike 'study-*' } |
    Sort-Object title
)
$plants = @(
  $catalog.modules |
    Where-Object { $_.category -eq 'Редкие растения' -and $_.id -notlike 'study-*' } |
    Sort-Object title
)
$contextDefinitions = @(
  [ordered]@{
    id = 'study-cocktails-classics'
    title = 'Классические коктейли: строим вкус, а не зубрим названия'
    description = 'Пятьдесят новых ситуационных заданий о составе, балансе, технике и подаче.'
    category = 'Коктейли'
    objectives = @('Отличать крепкую основу, модификатор и безалкогольную часть коктейля', 'Читать пропорции как способ управлять балансом вкуса', 'Соотносить способ приготовления с текстурой и подачей')
    article = @'
# Классические коктейли: логика рецепта

Коктейль удобно читать не как список жидкостей, а как конструкцию. У многих рецептов есть основа с характером напитка, модификатор для сладости, горечи или аромата и компонент, который меняет плотность или освежает вкус.

## Четыре вопроса к рецепту

Какая основа задаёт характер? Что уравновешивает сладкое, кислое и горькое? Рецепт нужно взболтать или перемешать? Зачем нужна конкретная подача? Сначала отвечайте по одному признаку, затем читайте объяснение и связывайте его с полной картой рецепта.

Карточки описывают конкретные версии рецептов. Не используйте тест как руководство к употреблению алкоголя: возрастные правила, здоровье и безопасность важнее коллекции названий.
'@
    modules = $cocktails; heading = 'Ингредиенты'; lead = 'Какой коктейль описывает этот состав?'; group = 'cocktail'; prefix = 'Состав: '; subject = 'коктейль'
  }
  [ordered]@{
    id = 'study-drinks-world'
    title = 'Напитки мира: от чая до кофе и сезонных смесей'
    description = 'Пятьдесят новых заданий о технике, температуре, ингредиентах и контексте напитков.'
    category = 'Напитки'
    objectives = @('Различать настой, отвар, ферментацию и смешивание', 'Связывать напиток с культурным и климатическим контекстом', 'Читать рецепт критически и замечать роль температуры, времени и подачи')
    article = @'
# Напитки мира: техника и контекст

Одинаковое слово «напиток» скрывает разные процессы. Чай заваривают, кофе экстрагируют водой, лимонад смешивают, а некоторые традиционные рецепты строятся на ферментации. Вопросы ведут от действия и главного продукта к названию.

## Как не путать рецепты

Сначала найдите главный продукт: чайный лист, кофе, фрукт, зерно или молочную основу. Затем спросите, что меняет его характер: температура, специи, лёд, газирование или время. Названия могут иметь разные местные варианты, поэтому карточка всегда относится к указанной версии рецепта.
'@
    modules = $drinks; heading = 'Ингредиенты'; lead = 'Какому напитку соответствует этот состав или способ приготовления?'; group = 'drink'; prefix = 'Состав: '; subject = 'напиток'
  }
  [ordered]@{
    id = 'study-rare-plants'
    title = 'Редкие растения: формы, места обитания и сохранение'
    description = 'Пятьдесят новых полевых наблюдений о признаках, среде и точных названиях редких видов.'
    category = 'Редкие растения'
    objectives = @('Замечать признаки, по которым различают редкие растения', 'Связывать вид с местом обитания без романтизации редкости', 'Понимать, почему латинское название помогает проверить сведения о виде')
    article = @'
# Редкие растения: смотреть на среду, а не на сенсацию

Редкость растения почти никогда не объясняется одним необычным видом. На численность влияют площадь подходящей среды, размножение, сбор, инвазивные виды, пожары и изменение климата. В каждом вопросе есть три опоры: научное название, признак и место обитания.

## Как отвечать осмысленно

Латинское имя отличает похожие народные названия. Внешний признак помогает распознать растение, но его одного недостаточно. География подсказывает, почему сохранение вида связано с конкретным лесом, островом или пустыней. Не собирайте образцы в природе.
'@
    modules = $plants; heading = 'Как узнать'; lead = 'Какому редкому растению соответствует это наблюдение?'; group = 'plant'; prefix = ''; subject = 'растение'
  }
  [ordered]@{
    id = 'study-sports-portraits'
    title = 'Спортсмены: достижения, дисциплины и контекст'
    description = 'Пятьдесят живых эпизодов из спортивных карьер, а не список имён и медалей.'
    category = 'Известные спортсмены'
    objectives = @('Связывать достижение с дисциплиной и спортсменом', 'Замечать разницу между олимпийским турниром, чемпионатом мира и рекордом', 'Сравнивать спортивные сюжеты без выдёргивания результата из контекста')
    article = @'
# Спортсмены: читать результат вместе с контекстом

Спортивный факт становится интересным, когда за цифрой виден контекст. Рекорд относится к определённой дистанции, покрытию, весовой категории или турниру. Олимпийское золото и титул чемпиона мира отвечают на разные вопросы. Поэтому здесь каждый эпизод подаётся как короткая история, которую нужно связать со спортсменом.

## Как решать

Ищите в описании три якоря: дисциплину, соревнование и достижение. Затем проверьте, что именно измеряется: время, медаль, титул или серия побед. Если имя знакомо, не спешите отвечать: знакомая биография часто содержит несколько похожих успехов.

Карточки опираются на источники конкретных спортсменов. Для текущих рекордов и статистики сверяйтесь с официальной федерацией или организатором соревнования: результаты в спорте меняются.
'@
    modules = $sports; heading = 'Главное достижение'; lead = 'О чьей спортивной карточке идёт речь?'; group = 'sport'; prefix = ''; subject = 'спортсмен'
  }
  [ordered]@{
    id = 'study-world-dishes'
    title = 'Блюда мира: техника, продукт и место'
    description = 'Пятьдесят новых сюжетных заданий по кухням мира с техникой и контекстом приготовления.'
    category = 'Блюда мира'
    objectives = @('Распознавать блюдо по технике и ключевому продукту', 'Отличать региональное происхождение от единственного «национального» ярлыка', 'Запоминать блюда через готовку и контекст')
    article = @'
# Блюда мира: решаем по сцене приготовления

Здесь вопрос начинается не с названия блюда, а с кухонной сцены: маринад, тесто, общая кастрюля, тушение или приготовление на пару. Такой подход помогает запомнить блюдо через действие и продукт, а не через случайную ассоциацию со страной.

## Что искать в описании

Обратите внимание на три вещи: какая техника названа, что является главным продуктом и где в карточке расположен контекст. Одно и то же блюдо может иметь региональные варианты, поэтому правильный ответ относится к описанной карточке, а не к единственному «правильному» рецепту для всей кухни.

После ответа открывайте карточку: там можно сверить источник, изображение и исходное описание, из которого построен вопрос.
'@
    modules = $dishes; heading = 'Что это за блюдо'; lead = 'Какое блюдо лучше всего соответствует этой кухонной сцене?'; group = 'dish'; prefix = ''; subject = 'блюдо'
  }
)

$added = @()
foreach ($definition in $definitions) {
  if ($existing -contains $definition.id) { continue }
  $module = New-TopicModule -Id $definition.id -Title $definition.title -Description $definition.description -Category $definition.category -Article $definition.article -Objectives $definition.objectives -Candidates $definition.candidates
  $added += $module
}
foreach ($definition in $contextDefinitions) {
  if ($existing -contains $definition.id) { continue }
  $module = New-ContextModule -Id $definition.id -Title $definition.title -Description $definition.description -Category $definition.category -Article $definition.article -Objectives $definition.objectives -Modules $definition.modules -Heading $definition.heading -Lead $definition.lead -GroupKind $definition.group -FactPrefix $definition.prefix -Subject $definition.subject
  $added += $module
}
if ($added.Count -eq 0) {
  Write-Output 'No new topic modules needed.'
  exit 0
}

$block = @($added | ConvertTo-Json -Depth 12)
$block = $block -replace '^\[\r?\n', '' -replace '\r?\n\]\s*$', ''
$block = '  ' + ($block -replace "`r?`n", "`r`n  ")
if ($raw -notmatch '\r?\n  \]\r?\n\}\s*$') {
  throw 'Catalog footer is not in the expected modules-array form.'
}
$updated = [regex]::Replace($raw, '\r?\n  \]\r?\n\}\s*$', ",`r`n$block`r`n  ]`r`n}")
$updated | ConvertFrom-Json -Depth 100 | Out-Null
Set-Content -LiteralPath $CatalogPath -Value $updated -NoNewline
Write-Output "Added $($added.Count) independent thematic modules with 50 sourced questions each."
