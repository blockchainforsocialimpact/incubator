import pytest
import pandas as pd
from src.pollution_analyzer import PlasticPollutionAnalyzer

def test_load_data():
    analyzer = PlasticPollutionAnalyzer()
    df = pd.DataFrame({
        'region': ['A', 'B'],
        'plastic_type': ['PET', 'HDPE'],
        'tons_collected': [100, 200],
        'population': [1000, 2000]
    })
    analyzer.load_data(df)
    assert not analyzer.data.empty
    assert len(analyzer.data) == 2

def test_calculate_per_capita():
    analyzer = PlasticPollutionAnalyzer()
    df = pd.DataFrame({
        'region': ['A'],
        'plastic_type': ['PET'],
        'tons_collected': [100],
        'population': [1000]
    })
    analyzer.load_data(df)
    res = analyzer.calculate_per_capita_pollution()
    assert res['per_capita_tons'][0] == 0.1

def test_top_polluting_regions():
    analyzer = PlasticPollutionAnalyzer()
    df = pd.DataFrame({
        'region': ['A', 'B', 'C', 'A'],
        'plastic_type': ['PET', 'HDPE', 'PVC', 'PVC'],
        'tons_collected': [100, 300, 150, 50],
        'population': [1000, 2000, 1500, 1000]
    })
    analyzer.load_data(df)
    top = analyzer.get_top_polluting_regions(2)
    assert top == ['B', 'A']

def test_summary_report():
    analyzer = PlasticPollutionAnalyzer("test_db")
    df = pd.DataFrame({
        'region': ['A', 'B'],
        'plastic_type': ['PET', 'HDPE'],
        'tons_collected': [100, 200],
        'population': [1000, 2000]
    })
    analyzer.load_data(df)
    report = analyzer.generate_summary_report()
    assert report['total_tons_collected'] == 300
    assert report['top_polluting_region'] == 'B'
    assert report['record_count'] == 2
