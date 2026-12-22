# Сборка Android

Приложение загружает игру в системный WebView. Встроенный обработчик отдаёт HTML, JSON и карты из APK по локальному адресу. Сетевой доступ и чтение произвольных файлов отключены.

Нужны Bash, zip, sha256sum, JDK 17 или 21, Android SDK Platform 35 и Build Tools 35.0.0. Укажи каталог SDK в `ANDROID_HOME`. Из корня проекта выполни команды ниже. Первый вызов keytool нужен только для создания собственного ключа. Храни его за пределами репозитория.

```bash
export KEYSTORE="$HOME/skyline.p12"
keytool -genkeypair -keystore "$KEYSTORE" -storetype PKCS12 -alias skyline -keyalg RSA -keysize 3072 -validity 10000
read -rsp 'Пароль хранилища ' KS_PASS
export KS_PASS
bash android/build.sh
unset KS_PASS
```

Скрипт заменит локальные файлы `downloads/Skyline.apk` и `downloads/Skyline.apk.sha256`. Для проверки выполни `(cd downloads && sha256sum -c Skyline.apk.sha256)`.

Для обновления поверх установленной версии нужен тот же ключ подписи. Сборка с другим ключом потребует отдельного имени пакета или удаления приложения с потерей локальных сохранений.
