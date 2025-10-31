import cv2
import csv
import os
import re
import easyocr
import json
import numpy as np


# config dependencias
try:
    reader = easyocr.Reader(['pt', 'en'])
except Exception as e:
    print(f"Erro: {e}")

# pré processamento imagem
def preprocess_image(image_path: str) -> np.ndarray | None: # de onde vem o image_path
    img = cv2.imread(image_path)
    if img is None:
        print(f"Erro: não foi possível carregar a imagem em {image_path}")
        return None
    
    hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
    h, s, v = cv2.split(hsv)
    clahe = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8))
    v_clahe = clahe.apply(v)
    hsv_clahe = cv2.merge([h, s, v_clahe])
    img_clahe = cv2.cvtColor(hsv_clahe, cv2.COLOR_HSV2BGR)

    cv2.imwrite("img_clahe.png", img_clahe) 
    return img_clahe
"""
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    cv2.imwrite("grayvers.png", gray) 
    blurred = cv2.GaussianBlur(gray, (3, 3), 0) # desfoque gaussiano p tentar amenizar o tresholding
    cv2.imwrite("blurredvers.png", blurred) 
    return gray

    avg_intensity = np.mean(blurred) # tentando fazer funcionar p fundos escuros
    # tresholding
    if avg_intensity < 127:
        # fundo escuro / text claro
        _, thresh = cv2.threshold(
            blurred, 
            0, 
            255, 
            cv2.THRESH_BINARY_INV + cv2.THRESH_OTSU
        )
    else:
        thresh = cv2.threshold(
            blurred, 
            0, 
            255, 
            cv2.THRESH_BINARY + cv2.THRESH_OTSU
        )

    # trab na dilatação
    #kernel = np.ones((1, 1), np.uint8)
    #thresh = cv2.dilate(thresh, kernel, iterations=1)
    kernel = np.ones((2, 2), np.uint8) # Kernel 2x2 para um efeito notável
    thresh = cv2.erode(thresh, kernel, iterations=1)
    cv2.imwrite("debug_processado_adaptativo.png", thresh) # debugging
    return thresh 
    """

# exec ocr
def execute_ocr(preprocessed_image: np.ndarray) -> list:
    results = reader.readtext(preprocessed_image, detail=1)
    # res == (bbox, texto, confiança)
    # bbox é coords: [[x1, y1], [x2, y2], [x3, y3], [x4, y4]]

    print("--- PRIMEIRA IT OCR ---\n")
    print(results)
    print("\n--------------------------\n")
    return [text for (bbox, text, conf) in results]

# parsing/regex
def parse_and_clean_data(raw_text_list: list[str]) -> dict[str, Union[int, str]]:
    structured_data = {}

    # chaves de busca
    relevant_keys = {
        "Valor Energetico": "valor_energetico",
        "Proteinas": "proteinas",
        "Carboidratos": "carboidratos",
        "Acucares": "acucares",
        "Gorduras Totais": "gorduras_totais",
        "Fibra Alimentar": "fibra_alimentar",
        "Sodio": "sodio",
        "INGREDIENTES": "ingredientes"
    }
    
    # normalização
    full_text = " ".join(raw_text_list)
    
    # remoção acentuação etc
    full_text = " ".join(raw_text_list).upper()
    full_text = re.sub(r'[ÉÍÓÇÃÕ]', lambda m: m.group(0).replace('É', 'E').replace('Í', 'I').replace('Ó', 'O').replace('Ç', 'C').replace('Ã', 'A').replace('Õ', 'O'), full_text)
    
    patterns = {
        "valor_energetico": r"(VALOR EN.*?TICO|VELONEN.*?).*?(\d+[.,\s]?\d*)\s*(KCAL|KJ|CAL)", 
        "carboidratos": r"(CARBOIDRATOS|CARC.*DAR)\s*.{0,15}?(\d+[.,\s]?\d*)", 
        "acucares": r"(ACUCARES|ASUOS.*)\s*.{0,15}?(\d+[.,\s]?\d*)", 
        "proteinas": r"PROTEINAS\s*.{0,15}?(\d+[.,\s]?\d*)",
        "gorduras_totais": r"(GORDURAS TOTAIS|GORO.*S)\s*.{0,15}?(\d+[.,\s]?\d*)",
        "fibra_alimentar": r"FIBRA ALIMENTAR\s*.{0,15}?(\d+[.,\s]?\d*)",
        "sodio": r"SODIO\s*.{0,15}?(\d+[.,\s]?\d*)"
    }

    # regex
    for key_en, pattern_str in patterns.items():
        pattern = re.compile(pattern_str, re.DOTALL)
        match = pattern.search(full_text)
        if match:
            # group2 = valor, group3 = unidade
            raw_value = match.group(2).replace(',', '.')
            unit = match.group(3).lower() if key_en == "valor_energetico" and len(match.groups()) > 2 else ''

            # limpeza/formatação
            try:
                if key_en == "valor_energetico":
                    if 'kcal' in unit:
                        structured_data[key_en] = int(float(raw_value))
                
                elif key_en in ["carboidratos", "acucares", "proteinas", "gorduras_totais", "fibra_alimentar"]:
                    structured_data[key_en] = f"{float(raw_value):.1f}{unit}"
                
                elif key_en == "sodio":
                    structured_data[key_en] = f"{int(float(raw_value))}mg"

            except ValueError:
                pass
        
    ingredientes_pattern = re.compile(r"INGR.*?ENTES:(.*?)CONTEM GLUTEN", re.DOTALL)
    match_ing = ingredientes_pattern.search(full_text)
    if match_ing:
        structured_data["ingredientes"] = match_ing.group(1).strip()
    
    return structured_data




    for key_pt_raw, key_en in relevant_keys.items():
        
        # tratamento especial p ingredientes
        if key_en == "ingredientes":
            ingredientes_pattern = re.compile(
                rf"{re.escape(key_pt_raw)}[.:]?\s*(.*)",
                re.IGNORECASE | re.DOTALL 
            )
            match = ingredientes_pattern.search(full_text)
            if match:
                # até 500 chars
                structured_data[key_en] = match.group(1).strip()[:500] 
            continue
        
        # padrão nutrientes (chave + valor + unid)
        pattern = re.compile(
            rf"{re.escape(key_pt_raw)}.*?(\d+[.,\s]?\d*)\s*(kcal|kJ|g|mg|%)",
            re.IGNORECASE | re.DOTALL 
        )
        
        match = pattern.search(full_text)
        
        if match:
            raw_value = match.group(1).replace(',', '.') 
            unit = match.group(2).lower()
            
            cleaned_value = None
            
            # especial p/ nutrientes
            if key_en == "valor_energetico" and unit == 'kcal':
                cleaned_value = int(float(raw_value)) 
            else:
                 cleaned_value = f"{float(raw_value):.1f}{unit}" 

            if cleaned_value is not None:
                 structured_data[key_en] = cleaned_value

    return structured_data

# pipe
def process_nutrition_table(image_path: str):
    print(f"processando a imagem em {image_path}\n")

    preprocessed_img = preprocess_image(image_path)
    if preprocessed_img is None:
        return "erro preprocessds\n"

    raw_text = execute_ocr(preprocessed_img)
    print(f"\n blocos rec == {len(raw_text)}\n")
    print("--- TEXTO BRUTO DO OCR ---\n")
    print(raw_text)
    print("\n--------------------------\n")

    structured_data = parse_and_clean_data(raw_text)

    if structured_data:
        for key, value in structured_data.items():
            print(f"-> {key.capitalize().replace('_', ' ')}: {value}\n")

        calorias = structured_data.get('valor_energetico')
        acucares = structured_data.get('acucares')

        print(f"ENVIANDO P CONTADOR ----> calorias == {calorias} kcal, acucares == {acucares}\n")
    else:
        print("nao funfou -> nenhuma ext\n")

    return structured_data

def main():
    IMAGE_TO_TEST = 'sucrilhos.jpg'
    
    final_data = process_nutrition_table(IMAGE_TO_TEST)
    
    print("\n ressss:", final_data)

if __name__ == "__main__":
    main()
