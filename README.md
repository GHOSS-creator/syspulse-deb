# SysPulse Debian package

Практическая работа № 5. Мануйлов А. М., БСБО-25-25.

SysPulse печатает uptime, load average и сведения о памяти из /proc. Команда
syspulse --version показывает версию, которая также используется при сборке .deb.

Workflow запускается из ветки release на Windows x64 self-hosted раннере с
меткой syspulse-lab. Сборка и проверка идут в Linux-контейнерах Docker Desktop.
В проверочном контейнере APT сверяет подпись репозитория по открытому ключу
syspulse-archive.asc и устанавливает конкретную версию пакета.

Для учебного стенда Nexus должен быть доступен в Docker-сети prz5-apt.
В Actions Secrets задаются NEXUS_HOST (например, nexus:8081), NEXUS_USER
и NEXUS_PASSWORD. Открытый ключ должен соответствовать ключу подписи репозитория.
Локальные пароли и закрытый ключ в Git не входят.
