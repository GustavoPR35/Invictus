# Invictus
O _**Invictus**_ propõe ser uma solução _"tudo em um"_ focada em promover um estilo de vida mais saudável de forma simplificada: com o propósito de auxiliar na organização de treinos e dietas, o _**Invictus**_ ajuda o usuário a continuar engajado em uma jornada linear de saúde.
Assista o vídeo DEMO do app em [Youtube.com](https://youtu.be/GqrRLPaW_Dw)

https://github.com/user-attachments/assets/e28d7e70-3aab-4e13-bc61-313ece704fb9

## Alunos integrantes da equipe
* Enzo Castro Figueredo
* Gustavo Pereira Rodrigues
* Rian Eduardo Dias Lopes
* Rafael Soares Ianinni
* Sirius Victor Zevallos

## Professores responsáveis
* Cristiane Neri Nobre
* Cristiano Neves Rodrigues
* Ilo Amy Saldanha Rivero
* Pedro Henrique Ramos Costa
* Rosilane Ribeiro da Mota

## Descrição Geral e Funcionalidades Principais
O Invictus é um app desenvolvido em Flutter para combater a falta de consistência, falta de (ou dificuldade de acesso à) informação, e a dificuldade de acesso a profissionais qualificados na jornada de saúde, oferecendo:
* **Gerenciamento de treinos e dietas.**
    * _G. de treinos:_ Permite visualizar fichas e iniciar um exercício;
    * _G. de dietas:_ Inclui a tela de dietas e a funcionalidade de registro de refeição.
* **Recursos p/ profissionais da área:** Dashboard p/ acompanhamento de clientes e tela dedicada para o usuário com perfil de profissional.
* **Funcionalidades Sociais:** Sistema de adicionar amigos e de troca de mensagens.
* **Marketplace:** Sistema que permite contratação e visualização de profissionais baseado em parâmetros como preço, avaliação, etc.
* **Sistema de Gamificação:** Sistema de Leaderboards e Streaks para incentivar a consistência dos usuários.
* **Geolocalização:** Funcionalidades GPS p/ detectar se o usuário está em um "Centro de Treinamento" (CT - Academias, Piscinas/Escolas de Natação,  Escolas de Luta, Escolas de Dança, Pistas de Corrida etc).
* **Chatbot p/ suporte e orientação:** Assistente virtual integrado, desenvolvido p/ oferecer suporte e responder dúvidas, respeitando as diretrizes de comportamento.

## Estrutura de Arquivos:
Os repositórios são focados em uma aplicação Flutter, e se organizam da seguinte forma:

```
.
├── Artefatos/
│   ├── apresentacoes/ (Apresentações de sprints)
│   ├── design/ (Assets de design, fluxos de tela e mockups)
│   └── README.md
├── CITATION.cff
├── Codigo/
│   ├── invictus/ (Diretório principal do projeto em Dart/Flutter)
│   │   ├── android/
│   │   ├── ios/
│   │   ├── lib/ (Código do aplicativo)
│   │   │   ├── app/pages/ (Telas principais do app)
│   │   │   ├── core/models/ (Modelos de dados)
│   │   │   └── core/services/ (Outros serviços)
|   │   │   └── assets/ (Imagens, animações, etc)
├── Documentacao/
│   ├── descricaoAgenteIA.md (Descrição do funcionamento do Chatbot)
│   ├── diretrizesComportamentoSALUS.md (Doc de diretrizes do Chatbot)
├── estruturaRepo.txt
├── ...
└── README.md
```
Uma imagem completa dos diretórios/arquivos pode ser encontrada em `estruturaRepo.txt` (obtido a partir da execução do comando tree no diretório raiz). Os diretórios descritos acima em menor detalhe são:

* **'Artefatos/':** Contem todos os documentos de suporte do projeto, incluindo:
  * **_'apresentacoes/':_** Documentos das apresentações de Sprints (apresentacaoSprint1.pdf, ... apresentacaoSprint4.pdf).
  * **_'design/':_** Materiais de design e de interface como descrição do fluxo de telas ('FluxoTelasInvictus.pdf'), o design em suas versões de ideação ('moodboardInvictus.png') e oficial ('DesignInvictus.pdf'), mockups e assets de modo claro e escuro ('\*.zip', '\*.png').

* **'Codigo/invictus:** Diretório principal que contem todo o código-fonte do app (majoritariamente em Flutter), na estrutura padrão de um app.
  * **_'lib/':_** Armazena _de fato_ todo o código do aplicativo, dividida de forma modular visando separar a interface do usuário, a lógica de negócios e outros arquivos como os de inicialização. Inclui páginas ('lib/app/pages/\*'), recursos digitais estáticos, como imagens e animações ('lib/assets/\*'), componentes reutilizaveis/widgets ('lib/assets/presentation/\*') e modelos de dados, serviços externos, temas, enums, e outras utilidades ('lib/core/\*').
  * **_Outros:_** Arquivos que constituem a estrutura base do projeto, essenciais para a configuração e compilação do app. No entanto, eles não seguem uma estrutura individualizada para o Invictus. São estes configurações como 'analysis_options.yaml', 'firebase.json', 'pubspec.yaml', etc, etc... Arquivos de teste unitários de widgets ('test/'), pastas de plataforma ou compilação ('android/', 'ios/'... etc)
  
* **'Documentacao/:** Pasta dedicada à documentação técnica e específica de funcionalidades-chave e diretrizes do projeto, como 'descricaoAgenteIA.md', que detalha sobre o desenvolvimento e funcionamento do Agente de IA (Chatbot), 'diretrizesComportamentoSALUS.md', que contem as diretrizes comportamentais do Agente, definindo suas regras de interação e conduta ética, e 'descricaoOCR.md', que descreeve as especificações da funcionalidade de Reconhecimento Óptico de Caracteres (OCR) que seria utilizada para o registro de refeição.

## Tecnologias utilizadas
* **Flutter e Dart:** Tecnologias majoritárias utilizadas para o desenvolvimento mobile;
* **Firebase:** Utilizado para Backend e Banco de dados, em serviços como os de chat, autenticação, etc.
* **Geolocator:** Para serviços de localização, isso é, GPS e deteclão dos centros de treinamento (CTs).
* **API Google Gemini:** Para desenvolvimento do Chatbot.
* **Python/EasyOCR:** Seria utilizado para o OCR em Registro de Refeições.

## Instruções de utilização
#### Configurações de Ambiente
1. Clonar o repositório através da interface Github ou com o comando git clone:
```git clone git@github.com:ICEI-PUC-Minas-CC-TI/plmg-cc-ti4-2025-2-g04-invictus.git```

2. Acessar a pasta do projeto, isso é: 'Codigo/invictus/':
```cd plmg-cc-ti4-2025-2-g04-invictus/Codigo/invictus```

3. Instalar as dependências flutter:
```flutter pub get```

#### Configurações do Firebase
O backend do app depende de um projeto Firebase para armazenamento de dados e autenticação de usuários.
> **IMPORTANTE:** Atualmente o banco de dados está configurado em uma conta particular, e p/ acessar os dados e utilizar o aplicativo, você precisará das credenciais ou ser adicionado como colaborador ao projeto!

1. Obter arquivo de configurações:
   1. **Android:** `google-services.json`
   2. **iOS:** `GoogleService-Info.plist`

3. Inserir o arquivo no projeto, colocando os arquivos de configuração nos respectivos diretórios:
   1. **Android:** mover `google-services.json` para o dir. `andoid/app/`
   2. **iOS:** mover `GoogleService-Info.plist`para o dir `iOS/Runner/`

#### Execução do app
Após a configuração do Flutter e do Firebase, execute o aplicativo no dispositivo ou emulador  através do comando:
```flutter run```

## Contribuiçoes dos Integrantes
* **Enzo Castro Figueredo:** Desenvolvimento de telas, desenvolvimento do Chatbot, integração do Chatbot-Firebase, desenvolvimento backend (sistema de amizade e leaderboard).
* **Gustavo Pereira Rodrigues:** Desenvolvimento de telas, desenvolvimento backend (sistema de Streak e feature de iniciar treino), integração c/ Firebase.
* **Rian Eduardo Dias Lopes:** Desenvolvimento de telas, desenvolvimento backend (implementação do sistema de GPS e lógica para detecção de CTs), integração com Geolocator, Modelagem do Banco de Dados.
* **Rafael Soares Ianinni:** Desenvolvimento de telas, desenvolvimento backend das fichas de treino, criação do dashboard para profissionais e marketplace, integração c/ Firebase.
* **Sirius Victor Zevallos:** Desenvolvimento UX/UI, organização das tarefas, definição e organização da arquitetura do software, desenvolvimento do Chabot e OCR.
 
![commits](https://github.com/user-attachments/assets/c5bf7712-46e4-4784-9eae-d66b7b3125be)

## Limitações e Melhorias
Esta seção descreve os principais pontos de limitação identificados na versão atual do Invictus, bem como as melhorias previstas para versões futuras. Elas são:

#### Limitações
* **Identidade Visual Básica:** Embora funcional, a ID Visual do app apresenta elementos "genéricos" dentro do desenvolvimento móvel, o que reduz o impacto da marca. A falta de um estilo visual único também compromete a lembrança e reconhecimento do aplicativo.
* **Falta de Estratégias Concretas de Persuasão:** O app utiliza princípios muito básicos da UX persuasiva, com quase nenhum uso de estratégias de design comportamental que incentivam engajamento recorrente. Isso pode impactar negativamente na retenção e preferência de usuários.
* **Navegação Escondida:** Funcionalidades como o marketplace de profissionais, estão relativamente escondidas na arquitetura de navegação do app: o fluxo para essas áreas é pouco intuitivo.
* **Módulo de OCR:** O módulo de reconhecimento de texto, que deveria interpretar informações de rótulos de alimentos, teve uma performance insuficiente para uso em produção. Ele atingiu desempenho bom em 7 de 10 testes, mas apresentou erros relevantes, como leitura incorreta de caractéres similares (como '6' e '8') e dificuldade em lidar com perspectiva e iluminação variável.

#### Melhorias
* **Fortalecimento da Identidade Visual:** Geração de uma identidade visual mais original e impactante para o app e para a marca, em uma revisão completa da paleta de cores, iconografia e principalmente dos componentes de UI.
* **Implementação de UX Persuasiva:** O estudo e introdução de técnicas de persuasão e engajamento devem aumentar significativamente a retenção.
* **Melhoria de Navegação e Mudanãs no Fluxo de Telas:** Uma revisão completa do fluxo de navegação para fazer o acesso ao marketplace e outras funcionalidades secundárias ser mais fácil e "óbvio".
* **Melhoria do Módulo de OCR:** O módulo atual precisa ser substituído ou retrabalhado para alcançar padrões de precisão compatíveis com o uso, permitindo uma leitura de informações com confiançã mais alta.
* **Implementação de CV para Análise de Pratos:** Retomada da ideia original do uso da IA, um módulo de visão computacional que permiti que o usuário tire uma foto do prato e receba uma estimativa de calorias.
* **Sistema de Detecção de Presença em CTs:** Uma nova função em que, ao detectar que o user está em uma academia/CT por mais de cinco minutos, sem utilizar o app, ele envia uma notificação sugerindo o inicio o treino.
* **Recomendações Sociais:** Funcionalidade de "encontrar um gymbro", buscando estimular um senso de comunidade. Para isso, o aplicativo deve incluir um sistema de recomendação de amizades baseado em localizações e horários frequentes em comum, além de objetivos similares.
