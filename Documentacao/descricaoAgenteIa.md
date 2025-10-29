# Documentação Agente de IA INVICTUS
## Resumo

Esse documento tem como intenção descrever o propósito e implementação do agente de IA do aplicativo Invictus.

> "Um agente de inteligência artificial é um programa de software que pode interagir com seu ambiente, coletar dados e usar os dados para realizar tarefas  (...) O agente faz, automaticamente, perguntas diferentes ao cliente, pesquisa informações em documentos internos e responde com uma solução. Com base nas respostas do cliente, ele determina se pode resolver a consulta por si só ou deve passá-la para um ser humano."

_[AWS - O que são agentes de IA?](https://aws.amazon.com/pt/what-is/ai-agents/#:~:text=Um%20agente%20de%20intelig%C3%AAncia%20artificial,la%20para%20um%20ser%20humano)_

## Especificações
#### Da Função do Agente
1. O agente deve assumir o papel de um(a) nutricionista e/ou personal trainer para responder dúvidas em relação à dieta e/ou exercícios físicos.
2. O agente deve ser configurado para seguir as diretivas do arquivo "Diretrizes de Comportamento SALUS", modelada a partir do _[Atlas Curatorial Device](https://github.com/bmad-code-org/BMAD-METHOD/blob/main/bmd/agents/doc-keeper-sidecar/instructions.md)_, instruções de comportamento do agente do método BMAD.
3. O acesso ao agente deve ser feito através das páginas "minhas dietas" (nutricionista), "meus treinos" (personal trainer)
#### Da Arquitetura do Agente
1. O agente deverá ser implementado através do [ **_INSIRA AQUI O MODELO + DESCRIÇÃO DO MODELO --- ex: [Google Gemini 2.5 Flash (modelo de linguagem)](link.com.commmm.br)** ]
2. O agente deve ser implementado se baseando nos pilares a seguir, para a garantia do melhor comportamento e capacidade de resposta:

| Componente  | Descrição |
| ------------- |:-------------:|
| Modelo Base (LLM) | [ **_INSIRA AQUI O MODELO + DESCRIÇÃO DO MODELO --- ex: [Google Gemini 2.5 Flash (modelo de linguagem)](link.com.commmm.br)** ]. Responsável pelo processamento de linguagem natural, raciocínio e transmissão de informações coerentes...    |
| Instruções do Sistema     | Campo de instruções de comportamento fornecido à API do LLM no início da conversa com o usuário; onde o conteúdo do arquivo "Diretrizes de Comportamento SALUS" vai ser injetado. Isso garante que o agente assuma o papel correto e siga as diretrizes de conduta determinadas.     |
| Acesso RAG (Retrieval-Augmented Generation)      | Mecanismo de consulta p/ uma base de dados externa de dados;  o RAG permite que o agente consulte documentos externos para fornecer respostas mais precisas. Vamos utilizar as bases [ **_INSIRA AQUI O NOME DA BASE DE DADOS --- ex: [Exercícios Físicos BD](https://github.com/joao-gugel/exercicios-bd-ptbr)_** ] e ...  |

#### Do Mapeamento das Funções
[[[aqui cabe um mapeamento das funções que o agente vai precisar acessar para funcionar, como por exemplo "exercicio.get.peso() ou similares..."]]]

####  Das Configurações de Segurança, Privacidade etc...
[[[aqui cabe uma descrição das configurações de segurança/privacidade, como uma descrição do uso da memória do chat (se houver --- ex: o agente se lembra de conversas anteriores com o usuário?), o disclaimer do agente (ex: "eu sou só um agente de IA, não sou uma pessoa real, e posso cometer erros pelos quais não consigo me responsabilizar, sempre verifique informações", etcetc)]]]
