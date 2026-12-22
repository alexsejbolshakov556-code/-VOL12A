# Структура функций

Браузер отправляет POST /calc с командой, числами и знаком. Сервер PocketCalc.lpr передаёт поля функции History.Process. Для добавления и изменения вызывается Core.Expression. ParseNumber проверяет запись чисел, Calculate выполняет операцию, Display формирует текст результата.
~~~mermaid
flowchart TD
 UI[assets/index.html] --> Server[PocketCalc.HandleRequest]
 Server --> H[History.Process]
 H --> F[history.txt]
 H --> E[Core.Expression]
 E --> P[ParseNumber]
 E --> C[Calculate]
 E --> D[Display]
~~~
## Вычисление
~~~mermaid
sequenceDiagram
 participant U as Браузер
 participant H as History
 participant C as Core
 participant F as Файл
 U->>H: add через сервер
 H->>C: Expression
 alt верные числа
 C-->>H: строка результата
 H->>F: сохранить
 H-->>U: обновлённый список
 else ошибка
 C-->>H: исключение
 H-->>U: HTTP 400
 end
~~~
## Редактирование
~~~mermaid
sequenceDiagram
 participant U as Браузер
 participant H as History
 participant C as Core
 participant F as Файл
 U->>H: list
 H->>F: прочитать
 H-->>U: список
 U->>H: edit, индекс и числа
 H->>C: пересчитать
 C-->>H: новая строка
 H->>F: заменить набор
 H-->>U: обновлённый список
~~~

Графические версии: [структура](diagrams/02_Структура_функций.png), [расчёт](diagrams/03_Расчёт.png), [редактирование](diagrams/04_Редактирование.png). TDashboard наследует TFPHTTPServer, а вычисления вынесены в отдельный модуль. При ошибке Core возвращает исключение, сервер отвечает HTTP 400, история не записывается.
