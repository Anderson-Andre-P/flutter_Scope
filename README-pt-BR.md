<!---
Titulo: Flutter Scope
Nome do repositório: flutter_Scope
Data do upload: 07.12.26
Cor do badge: 004AC6
-->

<h1 align="center" id="top">Flutter Scope</h1>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/flutter_Scope">
    <img alt="Feito por Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white&link=https://github.com/Anderson-Andre-P" />
  </a>
  <a href="https://www.linkedin.com/in/anderson-andre-pereira/">
    <img alt="Anderson André" src="https://img.shields.io/badge/-Anderson%20André-004AC6?style=for-the-badge&logo=Linkedin&logoColor=white" />
  </a>
  <img alt="Tamanho do repositório" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/flutter_Scope?style=for-the-badge&label=Repo%20Size:&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <img alt="Data do upload" src="https://img.shields.io/badge/flutter__scope-07.12.26-004AC6?style=for-the-badge&labelColor=004AC6">
  <img alt="Último commit no GitHub" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/flutter_Scope?style=for-the-badge&label=last%20commit:&labelColor=004AC6&color=004AC6">
  <img alt="Licença" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <a href="#sobre">Sobre</a> &#xa0; | &#xa0;
  <a href="#tecnologias">Tecnologias</a> &#xa0; | &#xa0;
  <a href="#como-contribuir">Como Contribuir</a> &#xa0; | &#xa0;
  <a href="#executando-o-projeto">Executando o Projeto</a> &#xa0; | &#xa0;
  <a href="#licença">Licença</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Autor</a>
</p>

<p align="center"><a href="README.md">English</a> &#xa0; | &#xa0; <b>Português (Brasil)</b></p>

## Demonstração

<p align="center"><img alt="Apps" src="docs/screenshots/apps.png" width="260"></p>

| Detalhes do app | Evidências |
| --- | --- |
| <img alt="Detalhes do app" src="docs/screenshots/detail.png" width="220"> | <img alt="Evidências" src="docs/screenshots/evidence.png" width="220"> |

| Pacotes | Insights |
| --- | --- |
| <img alt="Pacotes" src="docs/screenshots/packages.png" width="220"> | <img alt="Insights" src="docs/screenshots/insights.png" width="220"> |

| Compartilhar | Configurações |
| --- | --- |
| <img alt="Compartilhar" src="docs/screenshots/share.png" width="220"> | <img alt="Configurações" src="docs/screenshots/settings.png" width="220"> |

| Escuro: Apps | Escuro: Insights | Escuro: Configurações |
| --- | --- | --- |
| <img alt="Apps, escuro" src="docs/screenshots/apps-dark.png" width="170"> | <img alt="Insights, escuro" src="docs/screenshots/insights-dark.png" width="170"> | <img alt="Configurações, escuro" src="docs/screenshots/settings-dark.png" width="170"> |

As capturas de tela foram feitas em um emulador Android, com os apps dele.
Os textos do app estão em inglês, como no design.

## Sobre

Você instala dezenas de apps e não sabe com o que foram feitos. O Flutter Scope
olha dentro deles e mostra quais foram feitos com Flutter, com qual versão do
Dart e do Flutter, e o que há em cada um. Mostra também quantos dos seus apps
usam Flutter, os pacotes que eles compartilham e as versões em uso.

Tudo é lido dos arquivos APK do seu próprio celular. O app não tem conta nem
backend, e nada é enviado para fora.

#### Como funciona

1. **Escanear.** O app lista seus apps instalados e abre o APK de cada um para
   procurar as marcas que um framework deixa. Nada é alterado nesta etapa.
2. **Detectar.** `libflutter.so` e os assets do Flutter indicam Flutter; a
   versão do Dart é lida do próprio motor. React Native é reconhecido pelo
   bundle e pelo runtime. O resto é nativo.
3. **Explorar.** Abra um app para ver as versões, os pacotes e as evidências
   que provam cada resultado, arquivo por arquivo.

| Sinal | O que é | De onde vem |
| --- | --- | --- |
| Motor | `libflutter.so` | O APK |
| Snapshot do Dart | `libapp.so` (builds de release) | O APK |
| Assets | `assets/flutter_assets/` | O APK |
| Versão do Dart | Texto dentro do motor | `libflutter.so` |
| Versão do Flutter | A estável que traz aquele Dart | Uma tabela no código |

#### Funcionalidades Implementadas

| Seção | O que faz |
| --- | --- |
| **Apps** | Os apps instalados com ícone e framework, um resumo, busca e os filtros Flutter / All / Other. Puxe a lista para baixo para escanear de novo |
| **Scanning** | Progresso do scan, com os apps Flutter encontrados até agora. Pode ser interrompido |
| **Detalhes do app** | Visão geral (versões, SDK alvo, ABI, de onde foi instalado), Pacotes e Evidências, com a confiança do resultado |
| **Insights** | Quantos apps usam Flutter, os pacotes mais usados e as versões do Flutter. Atualiza ao voltar para a aba |
| **Compartilhar** | A lista de apps Flutter em CSV, JSON ou texto, pela folha de compartilhamento do sistema. O arquivo tem o nome, o nome do pacote e a versão do Flutter |
| **Configurações** | Incluir apps do sistema, detectar outros frameworks e o tema: System, Dark ou Light |

#### Limites

O que o app consegue e o que não consegue dizer:

- **Só Android.** O iOS não deixa um app ler o que mais está instalado; por isso,
  no iOS (e nos testes), o app escaneia um aparelho de mentira.
- **A versão do Flutter é uma faixa.** O APK guarda só a versão do Dart, então o
  app mostra `3.22.x`, nunca `3.22.2`. Um Dart que não está na tabela aparece
  como desconhecido, em vez de adivinhado.
- **Os pacotes são parciais.** O `pubspec.lock` não vai dentro de um APK. O app
  lista os pacotes que embalam assets e os plugins nativos que encontra, sem
  versões.
- **`QUERY_ALL_PACKAGES`.** É como o app enxerga todos os apps instalados. A
  Google Play restringe essa permissão a apps cuja finalidade principal depende
  dela, então uma publicação na Play exige essa declaração.
- **Um outro framework.** Além do Flutter, só o React Native é detectado. O
  resto conta como nativo.
- **Ainda sem efeito.** "Scan on launch" e as chaves de notificação são salvas,
  mas ainda não fazem nada.

#### Principais Conquistas

- [x] Clean Architecture por feature, com as camadas verificadas por scripts
- [x] As regras de detecção são Dart puro, testadas sem aparelho
- [x] O leitor de APK conferido contra um `libflutter.so` real
- [x] Temas claro e escuro; o escuro atinge contraste AA em todos os pares verificados
- [ ] Versões dos pacotes
- [ ] Suporte a iOS
- [ ] Primeira versão pública

## Tecnologias

O projeto foi desenvolvido utilizando as seguintes tecnologias e ferramentas:

### Mobile

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [Kotlin](https://kotlinlang.org/)

### Arquitetura

Clean Architecture por feature: o domínio é Dart puro, a interface é Flutter, e
o Kotlin é usado só para o que o Dart não faz: listar os apps instalados e ler
os APKs deles.

- [Bloc](https://bloclibrary.dev/)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Plataforma

- [share_plus](https://pub.dev/packages/share_plus)
- [shared_preferences](https://pub.dev/packages/shared_preferences)

### Testes

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)

## Como Contribuir

Se você deseja contribuir com o projeto, pode seguir estes passos:

#### Passo 1

Faça um fork deste repositório e clone-o na sua máquina local usando o código abaixo.

```bash
git clone https://github.com/Anderson-Andre-P/flutter_Scope.git
```

#### Passo 2

Crie uma nova branch com um nome descritivo para a sua contribuição.

```bash
git checkout -b minha-feature
```

#### Passo 3

Implemente suas modificações ou adições. As regras do código estão em
[CLAUDE.md](CLAUDE.md).

#### Passo 4

Execute os testes necessários para garantir que suas alterações funcionam corretamente.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
```

#### Passo 5

Faça o commit das suas alterações e envie para o seu repositório. As mensagens
são em português, no formato `tipo(escopo): mensagem`.

```bash
git config core.hooksPath .githooks
git commit -m "feat(apps): adiciona minha funcionalidade"
```

#### Passo 6

Abra um pull request neste repositório, descrevendo suas alterações e fornecendo informações adicionais se necessário.

Depois que o seu pull request for mesclado, você pode apagar a sua branch.

## Executando o Projeto

### Desenvolvendo

Antes de executar, você precisa ter instalado o [Git](https://git-scm.com), o
[Flutter](https://flutter.dev/) 3.47 ou superior e o Android SDK, além de um
aparelho ou emulador Android. A detecção só funciona no Android.

```bash
# Clonando o repositório
$ git clone https://github.com/Anderson-Andre-P/flutter_Scope.git

# Acessando o diretório do projeto
$ cd flutter_Scope

# Instalando as dependências
$ flutter pub get

# Executando o projeto
$ bash scripts/run.sh
```

A configuração é opcional: copie `.env.example.json` para `.env.json` para
definir `API_BASE_URL` ou `SENTRY_DSN`. O app não precisa de nenhuma das duas.

### Gerando builds

```bash
$ bash scripts/build.sh apk
$ bash scripts/build.sh appbundle
```

### Ícone do app

O ícone foi desenhado no Figcraft, e as fontes dele estão em `assets/icon/`.
Para gerar os ícones de Android e iOS de novo:

```bash
$ dart run flutter_launcher_icons
$ git checkout ios/Runner.xcodeproj/project.pbxproj
```

O segundo comando desfaz uma alteração que a versão 0.14.4 do gerador faz, por
engano, no projeto do Xcode.

## Contato

Se você tiver dúvidas ou sugestões sobre o projeto, abra uma
[issue](https://github.com/Anderson-Andre-P/flutter_Scope/issues) ou entre em contato. Obrigado pelo
interesse e pelo apoio ao projeto!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## Licença

Este projeto está licenciado sob a Licença MIT. Leia o arquivo
[LICENSE](LICENSE.md) para mais detalhes.

<a href="#top">Voltar ao topo</a>
