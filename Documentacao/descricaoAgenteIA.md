# Documentação Agente de IA INVICTUS
## Resumo

Esse documento tem como intenção descrever o propósito e implementação do agente de IA do aplicativo Invictus. O Agente assume a persona de Nutricionista e Personal Trainer, fornecendo um feedback profissional e personalizado ao usuário.

> "Um agente de inteligência artificial é um programa de software que pode interagir com seu ambiente, coletar dados e usar os dados para realizar tarefas  (...) O agente faz, automaticamente, perguntas diferentes ao cliente, pesquisa informações em documentos internos e responde com uma solução. Com base nas respostas do cliente, ele determina se pode resolver a consulta por si só ou deve passá-la para um ser humano."

_[AWS - O que são agentes de IA?](https://aws.amazon.com/pt/what-is/ai-agents/#:~:text=Um%20agente%20de%20intelig%C3%AAncia%20artificial,la%20para%20um%20ser%20humano)_

## Especificações
#### Da Função do Agente
1. O agente deve assumir o papel de um(a) nutricionista e/ou personal trainer para responder dúvidas em relação à dieta e/ou exercícios físicos.
2. O agente deve ser configurado para seguir as diretivas do arquivo "Diretrizes de Comportamento SALUS", modelada a partir do _[Atlas Curatorial Device](https://github.com/bmad-code-org/BMAD-METHOD/blob/main/bmd/agents/doc-keeper-sidecar/instructions.md)_, instruções de comportamento do agente do método BMAD.
3. O acesso ao agente deve ser feito através das páginas "minhas dietas" (nutricionista), "meus treinos" (personal trainer)

#### Da Arquitetura do Agente
| Componente  | Descrição |
|:-------------:|-------------|
| Modelo Base (LLM) | _GPT-4o_ — modelo multimodal da OpenAI. Responsável pelo processamento de linguagem natural, raciocínio e transmissão de informações coerentes. |
| Instruções do Sistema     | Campo de instruções de comportamento fornecido à API do LLM no início da conversa com o usuário; onde o conteúdo do arquivo "Diretrizes de Comportamento SALUS" vai ser injetado. Isso garante que o agente assuma o papel correto e siga as diretrizes de conduta determinadas.|
| Acesso RAG (Retrieval-Augmented Generation) | Mecanismo de consulta p/ uma base de dados externa de dados;  o RAG permite que o agente consulte documentos externos para fornecer respostas mais precisas. Vamos utilizar as bases [Exercícios Físicos BD](https://github.com/joao-gugel/exercicios-bd-ptbr), [Guia Alimentar para a População Brasileira](https://www.gov.br/saude/pt-br/assuntos/saude-brasil/publicacoes-para-promocao-a-saude/guia_alimentar_populacao_brasileira_2ed.pdf/view) e [TACO(Tabela Brasileira de Composição de Alimentos](https://cfn.org.br/wp-content/uploads/2017/03/taco_4_edicao_ampliada_e_revisada.pdf)  |

#### Das Dependências do Agente
* [GPT-4o](https://openai.com/pt-BR/index/hello-gpt-4o/)
* [Chatbase](https://www.chatbase.co/)

#### Do Mapeamento das Funções
[[[aqui cabe um mapeamento das funções que o agente vai precisar acessar para funcionar, como por exemplo "exercicio.get.peso() ou similares..."]]]

####  Das Configurações de Segurança, Privacidade etc...
A segurança do agente é focada em um uso responsável da IA, e na proteção do usuário contra desinformação ou mau aconselhamento.
1. **Diretrizes de Comportamento (Safety Prompting):** Utilização estrita do arquivo "Diretrizes de Comportamento SALUS" ([Codigo/invictus/agenteIa/diretrizesComportamentoSALUS.md](https://github.com/ICEI-PUC-Minas-CC-TI/plmg-cc-ti4-2025-2-g04-invictus/blob/ai-integration/Codigo/invictus/agenteIa/diretrizesComportamentoSALUS.md)) como System Prompt, atuando como guardrail para evitar que o agente saia da persona ou forneça conselhos perigosos (ex: diagnósticos médicos, recomendações farmacológicas...), redirecionando o usuário para profissionais humanos sempre que necessário.
2. **Filtragem de Conteúdo da API:** Utilização dos filtros de segurança nativos do LLM (GPT) para bloquear respostas que contenham discurso de ódio, conteúdo explícito, jailbreaks ou informações que incentivem atividades perigosas.
3. **Controle de Acesso::** Restringir estritamente as funções que o agente pode chamar, limitando às funções de leitura de dados de treino/dieta.
