# Documentação do Aplicativo Mobile Invictus
## 01 – Objetivos do Aplicativo

O Invictus é um aplicativo mobile voltado para usuários que desejam iniciar, melhorar ou manter um estilo de vida saudável, integrando em um único ambiente digital ferramentas para organização de treinos, acompanhamento nutricional e conexão direta com profissionais qualificados das áreas de saúde, nutrição, educação física e bem-estar.

Os principais objetivos do Invictus são:

1. **_Facilitar a rotina de saúde do usuário_** - O aplicativo centraliza recursos essenciais para organização pessoal: registro e acompanhamento de treinos, visualização de metas, diário alimentar, ingestão calórica, macronutrientes e monitoramento diário do progresso.

2. **_Criar um ambiente motivador e orientado a metas_** - A plataforma utiliza elementos de engajamento, como streaks, visualização clara de metas e dashboards motivacionais, incentivando o usuário a manter uma continuidade saudável.

3. **_Oferecer personalização e autonomia_** - As funções permitem adaptação à realidade e às necessidades de cada usuário por meio de perfis, preferências, objetivos pessoais (ganho de massa, emagrecimento, condicionamento etc.) e histórico de atividades.

4. **_Aproximar profissionais e usuários_** - O Invictus cria um ecossistema onde profissionais podem divulgar seus serviços e usuários podem encontrá-los com facilidade. A plataforma funciona como um marketplace com busca por especialidade, perfil profissional, preços, credenciais e avaliações.

5. **_Oferecer suporte inteligente com IA especializada_** - O app inclui um agente de IA que atua como nutricionista e personal trainer, ajudando o usuário a interpretar seu plano alimentar, tirar dúvidas sobre exercícios, sugerir ajustes dentro da segurança e das diretrizes definidas, e oferecer orientações personalizadas baseadas nos dados do próprio usuário.

## 02 – Design (UI/UX)

O design do Invictus foi modelado considerando o material presente nos arquivos DesignInvictus.pdf e moodboardInvictus.png, além dos fluxos de telas e protótipos armazenados em Artefatos/design. A proposta segue uma estética moderna, energética e acessível, refletindo a missão do app de tornar a saúde algo simples, motivador e intuitivo.

#### Diretrizes Gerais de UI/UX
**_Estética Vibrante e Moderna_** - A paleta de cores se baseia em tons de verde-limão, neon e azul vibrante. Essas cores expressam vitalidade, energia e clareza, alinhadas ao moodboard.

O design privilegia:
* Alto contraste
* Legibilidade
* Destaque aos elementos mais importantes
* Uso de gradientes suaves e cores fluorescentes para criar dinamismo

#### Tipografia e Iconografia

**_Tipografia principal:_** Manrope (sans-serif moderna, limpa e equilibrada).

* Iconografia simples e minimalista, reforçando clareza e orientação rápida.
* Uso de ilustrações e elementos gráficos minimalistas para manter leveza e evitar sobrecarga visual.

#### Layout e Arquitetura da Informação

* Telas organizadas para minimizar esforço cognitivo.
* Estrutura “Tudo em um”, onde o usuário encontra treinos, dieta e profissionais de forma centralizada.
* Botões de ação de comandos claros (“Iniciar treino”, “Registrar refeição”, “Adicionar alimento”, “Falar com profissional”).
* Navegação inferior padrão, garantindo acessibilidade e consistência,

#### Experiência do Usuário (UX)

O **_Dashboard_** é o centro da experiência diária. Ele destaca:
* Streaks de treino e alimentação
* Progresso semanal
* Metas batidas
* Resumo rápido de treinos e ingestão alimentar

Essa estratégia visa aumentar a retenção e melhorar o engajamento do usuário, estimulando uma visão contínua do progresso.

O **_Onboarding_** prevê um fluxo simples e orientado, captando:
* Objetivo principal
* Peso, altura e dados físicos
* Preferências alimentares
* HHistórico de atividade física

Sendo projetado para rapidamente gerar personalização.

A **_UI de treino e dieta_** foi construída para ser objetiva e visual, com funcionalidades tudo-em-um:
* Listas de exercícios acessíveis e organizadas por grupos musculares
* Dados mostrados em componentes de alta clareza visual

Essas escolhas reduzem fricção, e tornam o uso diário rápido.

As telas do **_Marketplace_** apresentam:

* Filtros por especialidade
* Perfil completo com foto, serviços, credenciais e avaliações
* Acesso a chat integrado

A interface prioriza comunicação simples, confiável e profissional.

Visando **_Acessibilidade_**, o design inclui:

* Modo escuro
* Alto contraste
* Compatibilidade com leitores de tela
* Botões grandes e facilmente identificáveis

Esses recursos ampliam o uso para públicos diversos e reforçam boas práticas.

## 03 – Utilização de Inteligência Artificial

A utilização de IA no Invictus é fundamentada nos documentos diretrizesDeComportamentoSALUS.md e descricaoAgenteIA.md. O agente de IA é uma peça central do app e foi projetado para atuar como assistente especializado, oferecendo suporte contínuo e profissional ao usuário.

#### Função do Agente de IA

O agente é configurado para assumir exclusivamente a persona de um(a) nutricionista e personal trainer credenciado(a). Sua função é fornecer:

* Ajustes e recomendações dentro do plano alimentar
* Sugestões de treino
* Orientações sobre execução de exercícios
* Suporte motivacional
* Explicações sobre nutrientes, macronutrientes e técnicas de treino
* Ajuda na navegação do aplicativo

Mais informações sobre a Persona, Restrições, e Protocolos Operacionais do Agente de Ia podem ser encontrados em:
* [Documentacao/descricaoAgenteIA.md](https://github.com/ICEI-PUC-Minas-CC-TI/plmg-cc-ti4-2025-2-g04-invictus/blob/main/Documentacao/descricaoAgenteIA.md)
* [Documentacao/diretrizesComportamentoSALUS.md](https://github.com/ICEI-PUC-Minas-CC-TI/plmg-cc-ti4-2025-2-g04-invictus/blob/main/Documentacao/diretrizesComportamentoSALUS.md)
