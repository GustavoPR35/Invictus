# Documentação OCR INVICTUS
## Resumo

Esse documento tem como intenção descrever o propósito e implementação do sistema de OCR (Opter Character Recognition) implementado no aplicativo Invictus.

## Especificações
#### Da Função do OCR
> Vamos trabalhar com a [Tabela Nutricional do cereal Kelloggs ® Sucrilhos ® Original](https://www.kelloggs.com.br/pt_BR/products/sucrilhos-original-300g-product.html) como exemplo para explicar a arquitetura.

* O OCR deve ler a tabela nutricional de uma foto tirada pelo usuário, identificando informações relevantes sobre as quais o usuário deve se atentar;
* Por default, o OCR deve ler o valor energético do alimento, adicionando-o ao contador de calorias do usuário. No exemplo, 30g equivalem a 116kcal, o que adicionaria "116" ao contador. **OBS:** _É valido mencionar que dietas são medidas em quilocalorias, então as "calorias" contadas pelo contador são, na verdade, kcal._
* O OCR pode ler outras informações que sejam relevantes para o usuário, como fibras, proteínas, acúcares...  **Exemplo:** Um usuário numa dieta restritiva em acúcar pode setar o atributo "acúcares" em um outro contador, o que faria com que o OCR buscasse informações sobre o atributo na tabela nutricional. No exemplo, acúcares = 12g por porção, o que:
    * deve ser adicionado ao contador do usuário,
    * constitui uma porcentagem muito grande dessa porção: 12/30g ou 40%. Isso abre uma janela para que o usuário consuma o seu máximo de acúcar mais rápido. 
* O OCR deve fornecer as informações extraídas da tabela para o contador de calorias/acúcares, etc do usuário, assim como para o _Módulo de IA_, que propaga as informações relevantes para o usuário. **Exemplo:** seguindo o cenário acima, o _Módulo_ afirma "o alimento em questão possui 40% da sua composição de acúcares (12/30g), o que é considerado alto. Isso pode te levar a esgotar o seu consumo de acúcar muito rápido"...

#### Da Arquitetura do OCR
*

### Das dependências do OCR
* * [EasyOCR](https://github.com/JaidedAI/EasyOCR)
* * [OpenCV](https://opencv.org/)
* * Python

#### Do Mapeamento das Funções

#### Das Configurações de Segurança, Privacidade, etc...

## Implementação
1. **Fase 1 — Pré Processamento:** Executada através das funções disponíveis no OpenCV, visa otimizar a imagem da tabela nutricional.Inclui carregar/converter a imagem para tons de cinza, fazer o Thresholding e remoção de ruído e alinhamento/correção de perspectiva.
2. **Fase 2 — Execução do OCR:** Executada com o EasyOCR, para o qual a imagem é enviada após o pré-processamento. Inclui a execução do OCR e a coleta dos resultados.
3. **Fase 1 — Processamento e Estruturação de Dados:** Agrupamento dos pares chave-valor, isto é, informação-valor. Como por exemplo,"Valor Energético" = "116kcal = 487kJ" 
4. **Fase 1 — Pré Processamento:**





