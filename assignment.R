# В архиве letters вы найдете письма Льва Толстого в формате XML.
# Вам надо выполнить задание и закоммитить изменения. 
# Не меняйте структуру репозитория. Не переименовывайте файл с заданием.
# Не переименовывайте переменные.

# Извлеките из каждого файла том, дату и адресата и соберите эти данные в одну таблицу. 
# дата письма: в header — тег correspAction, тип sending — тег date, атрибут when;
# адресат: в header – тег correspAction, тип receiving — имя получателя (текст)
# том: в header — biblScope, юнит vol — номер тома 

# Применяйте trimws() к результату парсинга, чтобы избавиться от лишних строк. 

library(xml2) 
library(dplyr)
library(purrr)
 
if (!dir.exists("letters")) {
  unzip("letters.zip")
}

my_xmls <- list.files("./letters", pattern = "\\.xml$", full.names = TRUE, ignore.case = TRUE)

# пишем код для одного письма
test_xml <- my_xmls[1]
doc <- read_xml(test_xml)
ns <- xml_ns(doc) 

# дата письма
date <- xml_find_all(doc,"correspAction[@type='sending']") |> 
  xml_find_all(date, "date[@unit='when']")  |> 
  xml_text()               
     
# адресат письма
corresp <- xml_find_all(doc,"correspAction[@type='receiving']") |> 
  xml_find_all(corresp, "persName[@unit='ref']") |> 
  xml_text()

# том 

vol <- xml_find_all(doc,"biblScope[@unit='vol']") |> 
  xml_text()

### ---------------------------###
## теперь оборачиваем в функцию
read_letter <- function(xml_path) {

doc <- read_xml(xml_path)
ns <- xml_ns(doc) 

date <- xml_find_all(doc,"correspAction[@type='sending']") |> 
  xml_find_all(date, "date[@unit='when']")  |> 
  xml_text()
corresp <- xml_find_all(doc,"correspAction[@type='receiving']") |> 
  xml_find_all(corresp, "persName[@unit='ref']") |> 
  xml_text()
vol <- xml_find_all(doc,"biblScope[@unit='vol']") |> 
  xml_text()
  
  # записываем в тиббл
  res <- tibble(
    date = date, 
    corresp = corresp,
    vol = vol
  )
  
  return(res)
}


letters_tbl <- map_dfr(my_xmls, read_letter)
