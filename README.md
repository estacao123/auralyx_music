# Auralyx (Flutter)

App de streaming de música em Dark Mode, fiel ao protótipo do Figma (Auralyx / Design System UI Kit).

## Paleta oficial
| Token | Cor |
|---|---|
| Void | `#08090B` |
| Surface | `#17181B` |
| Primary | `#B77AFF` |
| Accent | `#20D6BC` |
| Text | `#F5F6FA` |

Fonte: **Inter** (via `google_fonts`).

## Telas (todas do Figma)
Login · Create Account · Verification Code · Home · Now Playing · Search · Playlist · Artist · Playback Error.
Library e Profile não existem no Figma e seguem o mesmo estilo.

## Estrutura
- `lib/theme/` — cores e tema global
- `lib/components/` — botão, campo, logo, bottom nav, play circle, linha de faixa
- `lib/screens/` — uma tela por arquivo (`main_shell.dart` = abas)
- `lib/models/` — dados mock e estado do player

## Como executar
```bash
cd auralyx_music
flutter create .     # gera android/ios/web (só na 1ª vez)
flutter pub get
flutter run
```
