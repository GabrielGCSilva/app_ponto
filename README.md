<a id="top"></a>

<div align="center">

# App Ponto

**🇧🇷** Sistema de controle de ponto eletrônico em Flutter, com app mobile para funcionários e painel web para administradores.
<br>
**🇺🇸** Electronic time-clock system built with Flutter, with a mobile app for employees and a web panel for administrators.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)
![Last commit](https://img.shields.io/github/last-commit/SEU-USUARIO/app_ponto) <!-- TODO: trocar SEU-USUARIO pelo usuário/organização real do GitHub -->
![Repo size](https://img.shields.io/github/repo-size/SEU-USUARIO/app_ponto) <!-- TODO: idem -->
<!-- TODO: badge de CI (não há pipeline de CI documentado) -->

[🇧🇷 Português](#pt) · [🇺🇸 English](#en)

</div>

---

<a id="pt"></a>

## 🇧🇷 Português

### Índice

1. [Sobre o projeto](#pt-sobre)
2. [Screenshots](#pt-screenshots)
3. [Funcionalidades](#pt-funcionalidades)
4. [Stack tecnológico](#pt-stack)
5. [Arquitetura](#pt-arquitetura)
6. [Estrutura de pastas](#pt-estrutura)
7. [Pré-requisitos](#pt-prerequisitos)
8. [Instalação](#pt-instalacao)
9. [Rodando o projeto](#pt-rodando)
10. [Build e deploy](#pt-build)
11. [Permissões necessárias](#pt-permissoes)
12. [Notas de segurança e privacidade](#pt-seguranca)
13. [Roadmap](#pt-roadmap)
14. [Contribuição](#pt-contribuicao)
15. [Licença](#pt-licenca)
16. [Contato](#pt-contato)
17. [Agradecimentos](#pt-agradecimentos)

<a id="pt-sobre"></a>

### Sobre o projeto

O App Ponto é um sistema de controle de ponto eletrônico desenvolvido em Flutter. Ele atende dois perfis: o **funcionário**, que registra o ponto pelo celular, e o **administrador**, que gerencia funcionários e frequência pela web.

**Problema que resolve:** o registro de jornada em papel ou planilha dificulta a conferência de horários, o cálculo de horas devidas e extras e a geração de relatórios mensais.

**Objetivo:**

- Simplificar o registro de ponto para o funcionário.
- Oferecer ao administrador uma plataforma para gestão de frequência.
- Gerar relatórios para controle de horas trabalhadas, devidas e extras.
- Reforçar o registro com autenticação do dispositivo (biometria ou senha) e geolocalização.

<a id="pt-screenshots"></a>

### Screenshots

#### Mobile (funcionário)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-login.jpg" alt="Tela de login do app mobile com campos de e-mail e senha" width="180"><br>
      <sub>Login</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-home.jpg" alt="Tela inicial com mapa OpenStreetMap, endereço atual e botão Bater Ponto" width="180"><br>
      <sub>Tela inicial: mapa e endereço atual</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-registrar-ponto.jpg" alt="Seleção do tipo de ponto: Entrada, Saída para Almoço, Retorno do Almoço e Saída" width="180"><br>
      <sub>Seleção do tipo de ponto</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-autenticacao.jpg" alt="Tela de escolha do método de autenticação antes de confirmar o registro" width="180"><br>
      <sub>Método de autenticação</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-ponto-registrado.jpg" alt="Mensagem de confirmação 'Entrada registrada com sucesso!' sobre o mapa" width="180"><br>
      <sub>Confirmação do registro</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-historico.jpg" alt="Histórico de pontos agrupado por mês e dia, com tipo, horário e endereço" width="180"><br>
      <sub>Histórico de pontos</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-perfil.jpg" alt="Tela de perfil do funcionário com matrícula, cargo, empresa e botões de histórico e alteração de senha" width="180"><br>
      <sub>Perfil do funcionário</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-permissao-localizacao.jpg" alt="Aviso 'Sem acesso ao local' quando a localização do dispositivo está desativada" width="180"><br>
      <sub>Aviso de localização desativada</sub>
    </td>
  </tr>
</table>

#### Web (administrador)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-dashboard.png" alt="Dashboard com cartões de funcionários, pontos do dia, alertas e horas extras, ações rápidas e últimos registros" width="440"><br>
      <sub>Dashboard</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-funcionarios.png" alt="Lista de funcionários com filtros Ativos, Inativos e Todos" width="440"><br>
      <sub>Lista de funcionários</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-cadastro-funcionario.png" alt="Formulário de cadastro de funcionário com dados pessoais, empresa e opções de administrador e ativo" width="440"><br>
      <sub>Cadastro de funcionário</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-registro-ponto-admin.png" alt="Registro manual de ponto pelo administrador, com lista dos últimos registros" width="440"><br>
      <sub>Registro de ponto (admin)</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-relatorios.png" alt="Relatório mensal em formato de espelho de ponto, com dias marcados como FALTA, FOLGA e FERIADO" width="440"><br>
      <sub>Relatório mensal (espelho de ponto)</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-relatorios-totais.png" alt="Totais do relatório: total previsto, efetivo, horas devidas, horas extras, extra 60% e 100%" width="440"><br>
      <sub>Totais do relatório</sub>
    </td>
  </tr>
</table>

<a id="pt-funcionalidades"></a>

### Funcionalidades

#### Funcionário (mobile)

| Funcionalidade          | Descrição                                                                    |
| ----------------------- | ---------------------------------------------------------------------------- |
| Bater ponto             | Registro de entrada, saída, saída para almoço e retorno, com autenticação     |
| Localização             | Georreferenciamento no momento do registro de ponto                          |
| Mapa OpenStreetMap      | Visualização da localização atual com marcador no mapa                       |
| Autenticação biométrica | Suporte a digital, reconhecimento facial e senha do dispositivo              |
| Histórico               | Visualização do histórico de registros de ponto                              |
| Perfil                  | Dados do funcionário (matrícula, cargo, empresa) e acesso ao histórico       |

#### Administrador (web)

| Funcionalidade            | Descrição                                                                       |
| ------------------------- | ------------------------------------------------------------------------------- |
| Dashboard                 | Visão geral com estatísticas de funcionários, pontos e alertas                  |
| Gestão de funcionários    | Cadastro, edição, ativação/desativação e exclusão; filtro por ativos/inativos   |
| Registro de ponto (admin) | Registro manual de pontos para qualquer funcionário                             |
| Relatórios mensais        | Espelho de ponto com horas devidas e extras                                     |
| Ajustes manuais           | Marcação de dias como FALTA, FOLGA ou remoção de ajustes                        |
| Seleção múltipla          | Aplicar FALTA ou FOLGA em vários dias simultaneamente                           |
| Exportação Excel          | Relatórios detalhados em formato Excel (.xlsx)                                  |
| Compartilhamento          | Links para compartilhar relatórios com outras pessoas                           |

<a id="pt-stack"></a>

### Stack tecnológico

#### Frontend

| Tecnologia                  | Versão   | Uso                              |
| --------------------------- | -------- | -------------------------------- |
| Flutter                     | 3.x      | Framework principal (mobile e web) |
| Provider                    | ^6.1.5+1 | Gerenciamento de estado          |
| Go Router                   | ^17.3.0  | Roteamento e navegação           |
| Flutter Local Notifications | ^17.0.0  | Notificações locais              |
| Lottie                      | ^2.7.0   | Animações                        |
| Flutter Map                 | ^7.0.0   | Mapa OpenStreetMap               |
| Shimmer                     | ^3.0.0   | Efeitos de carregamento          |

#### Backend e serviços

| Tecnologia         | Versão   | Uso                                  |
| ------------------ | -------- | ------------------------------------ |
| Firebase Core      | ^3.12.1  | Inicialização do Firebase            |
| Cloud Firestore    | ^5.6.5   | Banco de dados NoSQL em tempo real   |
| Firebase Auth      | ^5.5.1   | Autenticação de usuários             |
| Firebase Storage   | ^12.4.4  | Armazenamento de arquivos (fotos)    |
| Firebase Messaging | ^15.2.10 | Notificações push                    |

#### Utilitários

| Tecnologia             | Versão  | Uso                                      |
| ---------------------- | ------- | ---------------------------------------- |
| Geolocator             | ^12.0.0 | Geolocalização e GPS                     |
| Geocoding              | ^4.0.0  | Conversão de coordenadas em endereços    |
| Local Auth             | ^2.1.6  | Autenticação biométrica                  |
| Camera                 | ^0.10.5 | Câmera para foto de perfil               |
| Image Picker           | ^1.0.4  | Seleção de fotos                         |
| Excel                  | ^4.0.0  | Geração de arquivos Excel                |
| Share Plus             | ^12.0.2 | Compartilhamento de arquivos             |
| URL Launcher           | ^6.2.5  | Abertura de links externos               |
| Shared Preferences     | ^2.2.2  | Armazenamento local simples              |
| Flutter Secure Storage | ^9.0.0  | Armazenamento seguro de dados            |
| Connectivity Plus      | ^6.1.0  | Verificação de conectividade             |
| Dio                    | ^5.9.2  | Requisições HTTP                         |
| Intl                   | ^0.20.2 | Internacionalização                      |

> As versões acima vêm do README anterior; confirme em `pubspec.yaml`.

<a id="pt-arquitetura"></a>

### Arquitetura

O código é dividido em duas camadas principais:

- **`lib/core/`**: itens transversais ao app (serviços compartilhados como autenticação, localização e validação de ponto, tema e widgets de layout).
- **`lib/features/`**: um módulo por funcionalidade (`auth`, `dashboard`, `funcionario`, `perfil`, `ponto`, `relatorios`). Cada módulo agrupa seus `models`, `pages`, `providers` e, quando necessário, `services`.

O fluxo de dados típico segue **Provider → Service → Firestore**: as páginas observam os providers, que chamam os services, que acessam o Firebase.

```text
┌──────────────┐   ouve/chama   ┌──────────────┐   chama   ┌──────────────┐   lê/escreve   ┌───────────────┐
│  Pages/UI    │ ─────────────▶ │   Provider   │ ────────▶ │   Service    │ ─────────────▶ │   Firestore   │
│ (features/*) │ ◀───────────── │ (estado)     │ ◀──────── │ (core ou     │ ◀───────────── │ Auth/Storage  │
└──────────────┘  notifica UI   └──────────────┘  retorna  │  feature)    │    dados       └───────────────┘
                                                           └──────────────┘
```

**Serviços internos:** `auth_service`, `localizacao_service`, `validacao_ponto_service`, `ajuste_ponto_service`, `feriados_service`, `relatorio_service` e `excel_export_service` / `excel_export_helper`. O roteamento fica em `lib/routes/app_router.dart` (GoRouter).

<a id="pt-estrutura"></a>

### Estrutura de pastas

```text
lib/
├── core/
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── localizacao_service.dart
│   │   └── validacao_ponto_service.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       └── app_layout.dart
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── funcionario/
│   │   ├── models/
│   │   │   └── funcionario_model.dart
│   │   ├── pages/
│   │   │   ├── cadastrar_funcionario_page.dart
│   │   │   ├── funcionario_detalhes_page.dart
│   │   │   └── funcionarios_page.dart
│   │   └── providers/
│   │       └── funcionario_provider.dart
│   ├── perfil/
│   ├── ponto/
│   │   ├── models/
│   │   │   ├── alerta_ponto_model.dart
│   │   │   └── registro_ponto_model.dart
│   │   ├── pages/
│   │   │   ├── home_page.dart
│   │   │   ├── metodo_autenticacao_page.dart
│   │   │   ├── registro_ponto_admin_page.dart
│   │   │   └── registro_ponto_page.dart
│   │   └── providers/
│   │       ├── alerta_provider.dart
│   │       └── ponto_provider.dart
│   └── relatorios/
│       ├── models/
│       │   ├── ajuste_ponto_model.dart
│       │   └── relatorio_model.dart
│       ├── pages/
│       │   └── relatorios_page.dart
│       └── services/
│           ├── ajuste_ponto_service.dart
│           ├── excel_export_helper.dart
│           ├── excel_export_service.dart
│           ├── feriados_service.dart
│           └── relatorio_service.dart
├── routes/
│   └── app_router.dart
├── main.dart
└── firebase_options.dart
```

<a id="pt-prerequisitos"></a>

### Pré-requisitos

| Ferramenta       | Versão | Download                                          |
| ---------------- | ------ | ------------------------------------------------- |
| Flutter SDK      | 3.x    | [flutter.dev](https://flutter.dev)                |
| Dart SDK         | 3.x    | [dart.dev](https://dart.dev)                      |
| Android Studio   | 2023+  | [developer.android.com](https://developer.android.com/studio) |
| Conta Firebase   | –      | [firebase.google.com](https://firebase.google.com) |
| Git              | –      | [git-scm.com](https://git-scm.com)                |

<a id="pt-instalacao"></a>

### Instalação

**1. Clonar o repositório**

```bash
git clone https://github.com/SEU-USUARIO/app_ponto.git   # TODO: URL real do repositório
cd app_ponto
```

**2. Instalar dependências**

```bash
flutter pub get
```

**3. Configurar o Firebase**

1. Crie um projeto no [Firebase Console](https://console.firebase.google.com).
2. Ative os serviços **Authentication**, **Firestore** e **Storage**.
3. Gere a configuração do app:
   - **Android:** baixe o `google-services.json` e coloque em `android/app/`.
   - **Web (e demais plataformas):** gere o `lib/firebase_options.dart` com o FlutterFire CLI:

     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```

4. Configure as **regras de segurança do Firestore** antes de usar o app com dados reais (veja [Notas de segurança e privacidade](#pt-seguranca)).

<a id="pt-rodando"></a>

### Rodando o projeto

```bash
# Mobile (Android)
flutter run

# Mobile (iOS)
flutter run -d ios

# Web
flutter run -d chrome

# Web em modo release
flutter run -d chrome --release
```

<a id="pt-build"></a>

### Build e deploy

#### Android (APK)

```bash
# APK para celulares modernos (64 bits)
flutter build apk --release --target-platform android-arm64

# APK para celulares antigos (32 bits)
flutter build apk --release --target-platform android-arm

# APKs separados por arquitetura
flutter build apk --release --split-per-abi
```

Saída esperada de `--split-per-abi`:

```text
build/app/outputs/apk/release/
├── app-arm64-v8a-release.apk
├── app-armeabi-v7a-release.apk
└── app-x86_64-release.apk
```

#### Web (Firebase Hosting)

```bash
flutter clean
flutter build web --release
firebase deploy --only hosting
```

<!-- TODO: URL do deploy (Firebase Hosting) -->

<a id="pt-permissoes"></a>

### Permissões necessárias

O app usa recursos do dispositivo que exigem permissão em `android/app/src/main/AndroidManifest.xml`:

| Recurso                  | Uso no app                                   | Status                          |
| ------------------------ | -------------------------------------------- | ------------------------------- |
| Localização              | Georreferenciar o registro de ponto          | `[preencher]` confirmar no manifest |
| Biometria                | Autenticar o registro (digital/facial)       | `[preencher]` confirmar no manifest |
| Câmera                   | Foto de perfil                               | `[preencher]` confirmar no manifest |
| Notificações             | Notificações locais e push                   | `[preencher]` confirmar no manifest |

<!-- TODO: listar as permissões exatas declaradas no AndroidManifest.xml e, para iOS, as chaves do Info.plist -->

Sem a permissão de localização, o app exibe o aviso "Sem acesso ao local" (veja a captura em [Screenshots](#pt-screenshots)).

<a id="pt-seguranca"></a>

### Notas de segurança e privacidade

O App Ponto manipula dados pessoais (identificação, horários e localização). Recomendações para quem for publicar ou operar o sistema:

- **Regras do Firestore:** restrinja leitura e escrita por UID e por perfil (funcionário × administrador), de modo que cada funcionário acesse apenas os próprios registros. Não mantenha regras abertas em produção.
- **HTTPS:** sirva o painel web apenas via HTTPS (o Firebase Hosting já o fornece).
- **LGPD:** avalie base legal, finalidade, minimização, retenção e direitos dos titulares (Lei nº 13.709/2018) antes de coletar dados de colaboradores.
- **Credenciais:** não versione arquivos com chaves ou configurações específicas de ambiente que você não queira expor (por exemplo, `google-services.json` de projetos de produção).
- **Material de divulgação:** ao publicar screenshots, anonimize nomes, e-mails e endereços reais.

<!-- TODO: documentar as regras do Firestore efetivamente usadas pelo projeto -->

<a id="pt-roadmap"></a>

### Roadmap

> Itens abaixo são **sugestões**, não compromissos nem funcionalidades já planejadas.

- [ ] Testes automatizados (unitários e de widget) para os services de relatório e validação de ponto.
- [ ] Pipeline de CI (análise estática e testes) com GitHub Actions.
- [ ] Trilha de auditoria para ajustes manuais e registros feitos por administradores.
- [ ] Exportação de relatórios também em PDF.
- [ ] Internacionalização da interface (PT/EN).

<a id="pt-contribuicao"></a>

### Contribuição

1. Faça um fork do projeto.
2. Crie uma branch para sua alteração: `git checkout -b feature/minha-feature`
3. Faça o commit: `git commit -m "Descreve a alteração"`
4. Envie a branch: `git push origin feature/minha-feature`
5. Abra um Pull Request.

**Padrões de código**

- Formate o código com `dart format .` (equivalente atual do antigo `flutter format`).
- Siga as convenções do [Effective Dart](https://dart.dev/effective-dart).
- Documente funções públicas com comentários `///`.

<a id="pt-licenca"></a>

### Licença

Distribuído sob a licença MIT. Consulte o arquivo [LICENSE](LICENSE).

<a id="pt-contato"></a>

### Contato

**Gabriel Gimenes**

- E-mail: [gabrielgimenes.vot@gmail.com](mailto:gabrielgimenes.vot@gmail.com)
- LinkedIn: Gabriel Gimenes <!-- TODO: www.linkedin.com/in/gabriel-gimenes-9367b3318 -->

<a id="pt-agradecimentos"></a>

### Agradecimentos

- [Flutter](https://flutter.dev)
- [Firebase](https://firebase.google.com)
- [OpenStreetMap](https://www.openstreetmap.org)
- **Task**: agradecimento especial à empresa **Task**, que utilizou este projeto.

[⬆ Voltar ao topo](#top)

---

<a id="en"></a>

## 🇺🇸 English

### Table of contents

1. [About the project](#en-about)
2. [Screenshots](#en-screenshots)
3. [Features](#en-features)
4. [Tech stack](#en-stack)
5. [Architecture](#en-architecture)
6. [Folder structure](#en-structure)
7. [Prerequisites](#en-prerequisites)
8. [Installation](#en-installation)
9. [Running the project](#en-running)
10. [Build and deploy](#en-build)
11. [Required permissions](#en-permissions)
12. [Security and privacy notes](#en-security)
13. [Roadmap](#en-roadmap)
14. [Contributing](#en-contributing)
15. [License](#en-license)
16. [Contact](#en-contact)
17. [Acknowledgments](#en-acknowledgments)

<a id="en-about"></a>

### About the project

App Ponto is an electronic time-clock system built with Flutter. It serves two roles: the **employee**, who clocks in from a phone, and the **administrator**, who manages employees and attendance from the web.

**Problem it addresses:** tracking working hours on paper or spreadsheets makes it hard to verify clock times, calculate owed and overtime hours, and produce monthly reports.

**Goals:**

- Make clocking in simple for employees.
- Give administrators a platform to manage attendance.
- Generate reports to track worked, owed and overtime hours.
- Strengthen each record with device authentication (biometrics or password) and geolocation.

<a id="en-screenshots"></a>

### Screenshots

> The app interface is in Brazilian Portuguese.

#### Mobile (employee)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-login.jpg" alt="Mobile login screen with e-mail and password fields" width="180"><br>
      <sub>Login</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-home.jpg" alt="Home screen with an OpenStreetMap view, current address and a Clock In button" width="180"><br>
      <sub>Home: map and current address</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-registrar-ponto.jpg" alt="Record type selection: Clock In, Lunch Out, Lunch Return and Clock Out" width="180"><br>
      <sub>Record type selection</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-autenticacao.jpg" alt="Authentication method selection before confirming the record" width="180"><br>
      <sub>Authentication method</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-ponto-registrado.jpg" alt="Success message confirming the clock-in over the map" width="180"><br>
      <sub>Record confirmation</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-historico.jpg" alt="Time-record history grouped by month and day, with type, time and address" width="180"><br>
      <sub>Record history</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-perfil.jpg" alt="Employee profile with ID number, job title, company and history and change-password buttons" width="180"><br>
      <sub>Employee profile</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/mobile-permissao-localizacao.jpg" alt="'No location access' warning shown when device location is turned off" width="180"><br>
      <sub>Location-off warning</sub>
    </td>
  </tr>
</table>

#### Web (administrator)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-dashboard.png" alt="Dashboard with employee, daily records, alerts and overtime cards, quick actions and latest records" width="440"><br>
      <sub>Dashboard</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-funcionarios.png" alt="Employee list with Active, Inactive and All filters" width="440"><br>
      <sub>Employee list</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-cadastro-funcionario.png" alt="Employee registration form with personal data, company and admin/active toggles" width="440"><br>
      <sub>Employee registration</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-registro-ponto-admin.png" alt="Manual time record entry by the administrator, with a list of latest records" width="440"><br>
      <sub>Manual record entry (admin)</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-relatorios.png" alt="Monthly timesheet report with days marked as absence, day off and holiday" width="440"><br>
      <sub>Monthly report (timesheet)</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/web-relatorios-totais.png" alt="Report totals: expected, worked, owed and overtime hours, with 60% and 100% overtime" width="440"><br>
      <sub>Report totals</sub>
    </td>
  </tr>
</table>

<a id="en-features"></a>

### Features

#### Employee (mobile)

| Feature                  | Description                                                                  |
| ------------------------ | ---------------------------------------------------------------------------- |
| Clock in/out             | Records clock-in, clock-out, lunch out and lunch return, with authentication |
| Location                 | Geotags each time record                                                     |
| OpenStreetMap view       | Shows the current location with a map marker                                 |
| Biometric authentication | Supports fingerprint, face recognition and device password                   |
| History                  | Lists the employee's past time records                                       |
| Profile                  | Employee data (ID number, job title, company) and access to the history      |

#### Administrator (web)

| Feature                | Description                                                                   |
| ---------------------- | ----------------------------------------------------------------------------- |
| Dashboard              | Overview with employee, record and alert statistics                           |
| Employee management    | Create, edit, activate/deactivate and delete employees; active/inactive filter |
| Manual time entry      | Record time entries for any employee                                          |
| Monthly reports        | Timesheet with owed and overtime hours                                        |
| Manual adjustments     | Mark days as ABSENCE (FALTA), DAY OFF (FOLGA) or remove adjustments           |
| Multi-select           | Apply ABSENCE or DAY OFF to several days at once                              |
| Excel export           | Detailed reports as Excel (.xlsx) files                                       |
| Sharing                | Links to share reports with other people                                      |

<a id="en-stack"></a>

### Tech stack

#### Frontend

| Technology                  | Version  | Purpose                      |
| --------------------------- | -------- | ---------------------------- |
| Flutter                     | 3.x      | Main framework (mobile + web) |
| Provider                    | ^6.1.5+1 | State management             |
| Go Router                   | ^17.3.0  | Routing and navigation       |
| Flutter Local Notifications | ^17.0.0  | Local notifications          |
| Lottie                      | ^2.7.0   | Animations                   |
| Flutter Map                 | ^7.0.0   | OpenStreetMap map            |
| Shimmer                     | ^3.0.0   | Loading effects              |

#### Backend and services

| Technology         | Version  | Purpose                        |
| ------------------ | -------- | ------------------------------ |
| Firebase Core      | ^3.12.1  | Firebase initialization        |
| Cloud Firestore    | ^5.6.5   | Real-time NoSQL database       |
| Firebase Auth      | ^5.5.1   | User authentication            |
| Firebase Storage   | ^12.4.4  | File storage (photos)          |
| Firebase Messaging | ^15.2.10 | Push notifications             |

#### Utilities

| Technology             | Version | Purpose                            |
| ---------------------- | ------- | ---------------------------------- |
| Geolocator             | ^12.0.0 | Geolocation and GPS                |
| Geocoding              | ^4.0.0  | Coordinates to address conversion  |
| Local Auth             | ^2.1.6  | Biometric authentication           |
| Camera                 | ^0.10.5 | Camera for profile photo           |
| Image Picker           | ^1.0.4  | Photo selection                    |
| Excel                  | ^4.0.0  | Excel file generation              |
| Share Plus             | ^12.0.2 | File sharing                       |
| URL Launcher           | ^6.2.5  | Opening external links             |
| Shared Preferences     | ^2.2.2  | Simple local storage               |
| Flutter Secure Storage | ^9.0.0  | Secure data storage                |
| Connectivity Plus      | ^6.1.0  | Connectivity checks                |
| Dio                    | ^5.9.2  | HTTP requests                      |
| Intl                   | ^0.20.2 | Internationalization               |

> Versions come from the previous README; confirm them in `pubspec.yaml`.

<a id="en-architecture"></a>

### Architecture

The code is split into two main layers:

- **`lib/core/`**: cross-cutting code (shared services such as authentication, location and time-record validation, theme and layout widgets).
- **`lib/features/`**: one module per feature (`auth`, `dashboard`, `funcionario`, `perfil`, `ponto`, `relatorios`). Each module groups its `models`, `pages`, `providers` and, when needed, `services`.

Data typically flows **Provider → Service → Firestore**: pages listen to providers, providers call services, and services access Firebase.

```text
┌──────────────┐  listens/calls ┌──────────────┐   calls   ┌──────────────┐  reads/writes  ┌───────────────┐
│  Pages/UI    │ ─────────────▶ │   Provider   │ ────────▶ │   Service    │ ─────────────▶ │   Firestore   │
│ (features/*) │ ◀───────────── │   (state)    │ ◀──────── │ (core or     │ ◀───────────── │ Auth/Storage  │
└──────────────┘  notifies UI   └──────────────┘  returns  │  feature)    │      data      └───────────────┘
                                                           └──────────────┘
```

**Internal services:** `auth_service`, `localizacao_service`, `validacao_ponto_service`, `ajuste_ponto_service`, `feriados_service`, `relatorio_service` and `excel_export_service` / `excel_export_helper`. Routing lives in `lib/routes/app_router.dart` (GoRouter).

<a id="en-structure"></a>

### Folder structure

```text
lib/
├── core/
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── localizacao_service.dart
│   │   └── validacao_ponto_service.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       └── app_layout.dart
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── funcionario/
│   │   ├── models/
│   │   │   └── funcionario_model.dart
│   │   ├── pages/
│   │   │   ├── cadastrar_funcionario_page.dart
│   │   │   ├── funcionario_detalhes_page.dart
│   │   │   └── funcionarios_page.dart
│   │   └── providers/
│   │       └── funcionario_provider.dart
│   ├── perfil/
│   ├── ponto/
│   │   ├── models/
│   │   │   ├── alerta_ponto_model.dart
│   │   │   └── registro_ponto_model.dart
│   │   ├── pages/
│   │   │   ├── home_page.dart
│   │   │   ├── metodo_autenticacao_page.dart
│   │   │   ├── registro_ponto_admin_page.dart
│   │   │   └── registro_ponto_page.dart
│   │   └── providers/
│   │       ├── alerta_provider.dart
│   │       └── ponto_provider.dart
│   └── relatorios/
│       ├── models/
│       │   ├── ajuste_ponto_model.dart
│       │   └── relatorio_model.dart
│       ├── pages/
│       │   └── relatorios_page.dart
│       └── services/
│           ├── ajuste_ponto_service.dart
│           ├── excel_export_helper.dart
│           ├── excel_export_service.dart
│           ├── feriados_service.dart
│           └── relatorio_service.dart
├── routes/
│   └── app_router.dart
├── main.dart
└── firebase_options.dart
```

<a id="en-prerequisites"></a>

### Prerequisites

| Tool             | Version | Download                                          |
| ---------------- | ------- | ------------------------------------------------- |
| Flutter SDK      | 3.x     | [flutter.dev](https://flutter.dev)                |
| Dart SDK         | 3.x     | [dart.dev](https://dart.dev)                      |
| Android Studio   | 2023+   | [developer.android.com](https://developer.android.com/studio) |
| Firebase account | –       | [firebase.google.com](https://firebase.google.com) |
| Git              | –       | [git-scm.com](https://git-scm.com)                |

<a id="en-installation"></a>

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/SEU-USUARIO/app_ponto.git   # TODO: actual repository URL
cd app_ponto
```

**2. Install dependencies**

```bash
flutter pub get
```

**3. Set up Firebase**

1. Create a project in the [Firebase Console](https://console.firebase.google.com).
2. Enable **Authentication**, **Firestore** and **Storage**.
3. Generate the app configuration:
   - **Android:** download `google-services.json` and place it in `android/app/`.
   - **Web (and other platforms):** generate `lib/firebase_options.dart` with the FlutterFire CLI:

     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```

4. Configure the **Firestore security rules** before using the app with real data (see [Security and privacy notes](#en-security)).

<a id="en-running"></a>

### Running the project

```bash
# Mobile (Android)
flutter run

# Mobile (iOS)
flutter run -d ios

# Web
flutter run -d chrome

# Web in release mode
flutter run -d chrome --release
```

<a id="en-build"></a>

### Build and deploy

#### Android (APK)

```bash
# APK for modern phones (64-bit)
flutter build apk --release --target-platform android-arm64

# APK for older phones (32-bit)
flutter build apk --release --target-platform android-arm

# One APK per architecture
flutter build apk --release --split-per-abi
```

Expected output of `--split-per-abi`:

```text
build/app/outputs/apk/release/
├── app-arm64-v8a-release.apk
├── app-armeabi-v7a-release.apk
└── app-x86_64-release.apk
```

#### Web (Firebase Hosting)

```bash
flutter clean
flutter build web --release
firebase deploy --only hosting
```

<!-- TODO: deploy URL (Firebase Hosting) -->

<a id="en-permissions"></a>

### Required permissions

The app uses device features that require permissions in `android/app/src/main/AndroidManifest.xml`:

| Feature       | Use in the app                           | Status                                |
| ------------- | ---------------------------------------- | ------------------------------------- |
| Location      | Geotag each time record                  | `[fill in]` confirm in the manifest   |
| Biometrics    | Authenticate the record (fingerprint/face) | `[fill in]` confirm in the manifest |
| Camera        | Profile photo                            | `[fill in]` confirm in the manifest   |
| Notifications | Local and push notifications             | `[fill in]` confirm in the manifest   |

<!-- TODO: list the exact permissions declared in AndroidManifest.xml and, for iOS, the Info.plist keys -->

Without the location permission, the app shows a "No location access" warning (see the capture under [Screenshots](#en-screenshots)).

<a id="en-security"></a>

### Security and privacy notes

App Ponto handles personal data (identification, working hours and location). Recommendations for anyone publishing or operating the system:

- **Firestore rules:** restrict reads and writes by UID and role (employee × administrator), so each employee can only access their own records. Do not keep open rules in production.
- **HTTPS:** serve the web panel over HTTPS only (Firebase Hosting provides it).
- **Data protection law (LGPD, Brazil):** assess legal basis, purpose, minimization, retention and data-subject rights (Law No. 13,709/2018) before collecting employee data.
- **Credentials:** do not commit environment-specific keys or configuration you do not want exposed (for example, the `google-services.json` of a production project).
- **Promotional material:** when publishing screenshots, anonymize real names, e-mails and addresses.

<!-- TODO: document the Firestore rules actually used by the project -->

<a id="en-roadmap"></a>

### Roadmap

> The items below are **suggestions**, not commitments or already-planned features.

- [ ] Automated tests (unit and widget) for the report and time-record validation services.
- [ ] CI pipeline (static analysis and tests) with GitHub Actions.
- [ ] Audit trail for manual adjustments and records created by administrators.
- [ ] Report export to PDF as well.
- [ ] UI internationalization (PT/EN).

<a id="en-contributing"></a>

### Contributing

1. Fork the project.
2. Create a branch for your change: `git checkout -b feature/my-feature`
3. Commit your changes: `git commit -m "Describe the change"`
4. Push the branch: `git push origin feature/my-feature`
5. Open a Pull Request.

**Code standards**

- Format code with `dart format .` (the current equivalent of the old `flutter format`).
- Follow [Effective Dart](https://dart.dev/effective-dart) conventions.
- Document public functions with `///` comments.

<a id="en-license"></a>

### License

Distributed under the MIT License. See the [LICENSE](LICENSE) file.

<a id="en-contact"></a>

### Contact

**Gabriel Gimenes**

- E-mail: [gabrielgimenes.vot@gmail.com](mailto:gabrielgimenes.vot@gmail.com)
- LinkedIn: Gabriel Gimenes <!-- TODO: www.linkedin.com/in/gabriel-gimenes-9367b3318 -->

<a id="en-acknowledgments"></a>

### Acknowledgments

- [Flutter](https://flutter.dev)
- [Firebase](https://firebase.google.com)
- [OpenStreetMap](https://www.openstreetmap.org)
- **Task**: special thanks to **Task**, the company that used this project.

[⬆ Back to top](#top)
