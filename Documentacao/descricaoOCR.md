# Documentação do Módulo OCR INVICTUS
## Resumo
Esse documento tem como intenção descrever o propósito e implementação do sistema de OCR (Opter Character Recognition) implementado no aplicativo Invictus. O módulo de OCR é um pipeline de processamento que transforma fotos de tabelas nutricionais em dados estruturados e limpos, atuando como o motor de entrada de tais dados do sistema.

> "O reconhecimento ótico de caracteres (OCR) é uma tecnologia que usa extração automatizada de dados para converter rapidamente imagens de texto em um formato legível por máquina."
[_IBM - O que é OCR?_](https://www.ibm.com/br-pt/think/topics/optical-character-recognition#:~:text=O%20reconhecimento%20%C3%B3tico%20de%20caracteres,um%20formato%20leg%C3%ADvel%20por%20m%C3%A1quina.)

## Especificações
Vamos trabalhar com a [Tabela Nutricional do cereal Kelloggs ® Sucrilhos ® Original](https://www.kelloggs.com.br/pt_BR/products/sucrilhos-original-300g-product.html) como exemplo para explicar a arquitetura.

#### Da Função do OCR
* O OCR deve ler a tabela nutricional de uma foto tirada pelo usuário, identificando informações relevantes sobre as quais o usuário deve se atentar;
* Por default, o OCR deve ler o valor energético do alimento, adicionando-o ao contador de calorias do usuário. No exemplo, 30g equivalem a 116kcal, o que adicionaria "116" ao contador. **OBS:** _É valido mencionar que dietas são medidas em quilocalorias, então as "calorias" contadas pelo contador são, na verdade, kcal._
* O OCR pode ler outras informações que sejam relevantes para o usuário, como fibras, proteínas, acúcares...  **Exemplo:** Um usuário numa dieta restritiva em acúcar pode setar o atributo "acúcares" em um outro contador, o que faria com que o OCR buscasse informações sobre o atributo na tabela nutricional. No exemplo, acúcares = 12g por porção, o que:
    * deve ser adicionado ao contador do usuário,
    * constitui uma porcentagem muito grande dessa porção: 12/30g ou 40%. Isso abre uma janela para que o usuário consuma o seu máximo de acúcar mais rápido. 
* O OCR deve fornecer as informações extraídas da tabela para o contador de calorias/acúcares, etc do usuário, assim como para o _Módulo de IA_, que propaga as informações relevantes para o usuário. **Exemplo:** seguindo o cenário acima, o _Módulo_ afirma "o alimento em questão possui 40% da sua composição de acúcares (12/30g), o que é considerado alto. Isso pode te levar a esgotar o seu consumo de acúcar muito rápido"...

#### Da Arquitetura do OCR
| Componente  | Descrição |
|:-------------:|-------------|
| Módulo de Pré-Processamento | _OpenCV_ — Responsável por otimizar a imagem antes do processamento do OCR. |
| Motor de OCR | _EasyOCR_ — Responsável por detectar e reconhecer o texto da tabela nutricional nas imagens. |
| Módulo de Parsing | Uma função de processamento/estruturação que recebe o texto bruto do OCR e usa lógica de pareamento/regex para extrair as informações relevantes do texto. |
| Gateway de Integração com o Agente | Envio dos dados estruturados para sistemas externos, como o banco de dados, os contadores e a API do Agente de IA. |

### Das dependências do OCR
* [EasyOCR](https://github.com/JaidedAI/EasyOCR)
* [OpenCV](https://opencv.org/)
* Python 3.8.10

#### Do Mapeamento das Funções
[[[aqui cabe um mapeamento das funções que o agente vai precisar acessar para funcionar, como por exemplo "exercicio.get.peso() ou similares..."]]]

#### Das Configurações de Segurança, Privacidade, etc...
1. **Controle de Acesso** Todas as requisições ao Módulo OCR e armazenamento deste devem ser autenticadas e autorizadas (ex: via tokens JWT), garantindo que apenas usuários logados e autorizados possam processar ou salvar dados.

## Implementação
1. **Fase de Pré Processamento da Imagem:** Executada através das funções disponíveis no OpenCV, visa otimizar a imagem da tabela nutricional.Inclui carregar/converter a imagem para tons de cinza, fazer o Thresholding e remoção de ruído e alinhamento/correção de perspectiva.
2. **Fase de Execução do OCR:** Executada com o EasyOCR, para o qual a imagem é enviada após o pré-processamento. Inclui a execução do OCR e a coleta dos resultados.
3. **Fase de Processamento e Estruturação de Dados:** Ordenação dos dados obtidos pelo OCR. Inclui o agrupamento dos pares chave-valor, isto é, informação-valor, e limpeza/formatação dos dados. **Exemplo:** a chave "Valor Energético" tem o valor "116kcal = 487kJ", e após a limpeza "Valor Energético" = "116" (removendo a informação de kJ e a medida unitária kcal). A fase 3 visa obter um dicionário de dados limpos.
4. **Fase de Coleta dos Dados:** Inclui o armazenamento local dos dados relevantes para o usuário (no exemplo do usuário que tem uma dieta baixa em acúcares, o armazenamento seria das "calorias" e "acúcares") e o envio para contador.
5. **Fase de Análise e Feedback:** Integração com o agente, isso é, fornecer ao agente o dicionário de dados estruturados para análise e feedback.


