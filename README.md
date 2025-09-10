# Hermes Reply Challenge – Fase 5 (Banco de Dados + ML Básico)

Este pacote contém a modelagem relacional para dados de sensores industriais e um pipeline simples de **Machine Learning** para prever **overheat_risk** com base em **Temperature**, **Vibration** e **Current**.

## Arquivos
- `erd.png` – Diagrama ER.
- `schema_oracle.sql` – Script SQL (Oracle) para criação das tabelas.
- `sensor_readings.csv` – Leituras simuladas (1000 por sensor, 4 sensores).
- `ml_dataset_wide.csv` – Dataset agregado para ML com a coluna `overheat_risk`.
- `confusion_matrix.png` – Matriz de confusão do classificador.
- `temperature_timeseries.png` – Série temporal da temperatura com marcação de risco.
- `hermes_reply_ml.py` – Script de treino/avaliação.
- `hermes_reply_ml.ipynb` – Notebook equivalente.
- `ml_metrics.txt` – Métricas impressas (accuracy, relatório de classificação, matriz).

## Como executar
```bash
pip install numpy pandas scikit-learn matplotlib
python hermes_reply_ml.py
```

## Observação
O DDL é Oracle-flavored, mas adaptável para outros SGBDs.
