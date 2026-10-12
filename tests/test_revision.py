"""Guard revision-stage coverage and isolate unpublished local artifacts."""
from pathlib import Path
import subprocess
import unittest
ROOT = Path(__file__).resolve().parents[1]

class RevisionTests(unittest.TestCase):
    def test_reproduction_includes_revision_after_primary_models(self):
        pipeline = (ROOT/'03_analysis/run_analysis.sh').read_text()
        self.assertLess(pipeline.index('02_survey_analysis.R'), pipeline.index('11_revision_sensitivity.R'))
        self.assertIn('12_revision_figure.R', pipeline)

    def test_local_revision_artifacts_are_ignored(self):
        for name in ('03_analysis/models/absolute_sensitivity_model.rds',
                     '02_data/derived/medication_crossclassification.csv'):
            result = subprocess.run(['git', 'check-ignore', name], cwd=ROOT, capture_output=True)
            self.assertEqual(result.returncode, 0)

    def test_revision_result_comparator_detects_altered_estimate(self):
        import importlib.util
        import tempfile
        import shutil
        import pandas as pd
        spec = importlib.util.spec_from_file_location('comparison', ROOT/'06_validation/compare_results.py')
        module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as d:
            work = Path(d)
            shutil.copytree(ROOT/'04_outputs', work/'04_outputs')
            target = work/'04_outputs/results/absolute_standardized_contrasts.csv'
            frame = pd.read_csv(target); frame.loc[0, 'estimate'] += 0.001
            frame.to_csv(target, index=False)
            with self.assertRaises(AssertionError): module.compare(work)

if __name__ == '__main__': unittest.main()
