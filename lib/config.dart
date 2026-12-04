/// Cole aqui o seu client_id gratuito do Jamendo:
/// 1) Crie uma conta em https://devportal.jamendo.com
/// 2) Crie uma aplicação e copie o "Client ID"
/// 3) Substitua o texto abaixo
///
/// Enquanto o client_id não for preenchido, o app roda em MODO DEMO
/// (faixas de exemplo, sem áudio real).
const String jamendoClientId = 'c00e655e';

bool get hasJamendoKey =>
    jamendoClientId.isNotEmpty && !jamendoClientId.startsWith('COLE_');
