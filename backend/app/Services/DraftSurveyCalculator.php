<?php

namespace App\Services;

use App\Models\Vessel;
use RuntimeException;

class DraftSurveyCalculator
{
    public const VERSION = 'federal-dart-v2';

    /**
     * @param  array<string, float|int>  $readings
     * @param  list<float|int>  $deductables
     * @return array<string, float|int|string>
     */
    public function calculate(
        Vessel $vessel,
        array $readings,
        ?float $density,
        array $deductables,
    ): array {
        $this->requirePositive($vessel->lbp_m, 'LBP');
        $this->requirePositive($vessel->lbm_m, 'LBM');
        $this->requirePositive($vessel->lightship_mt, 'Lightship');
        foreach (['forward_mark_distance_m', 'mid_mark_distance_m', 'aft_mark_distance_m'] as $field) {
            if ($vessel->$field === null || !is_numeric($vessel->$field) || !is_finite((float) $vessel->$field)) throw new RuntimeException('Missing or invalid vessel mark distance: '.$field);
        }
        $requiredStations = ['FP', 'FS', 'MP', 'MS', 'AP', 'AS'];
        foreach ($requiredStations as $station) {
            if (! array_key_exists($station, $readings)) {
                throw new RuntimeException("Missing draft reading for {$station}.");
            }
            $this->requireRange((float) $readings[$station], 0, 30, $station);
        }

        $meanForward = ((float) $readings['FP'] + (float) $readings['FS']) / 2;
        $meanMid = ((float) $readings['MP'] + (float) $readings['MS']) / 2;
        $meanAft = ((float) $readings['AP'] + (float) $readings['AS']) / 2;
        $apparentTrim = $meanAft - $meanForward;

        $forwardCorrection = $apparentTrim * (float) $vessel->forward_mark_distance_m / (float) $vessel->lbm_m;
        $midCorrection = $apparentTrim * (float) $vessel->mid_mark_distance_m / (float) $vessel->lbm_m;
        $aftCorrection = $apparentTrim * (float) $vessel->aft_mark_distance_m / (float) $vessel->lbm_m;
        $correctedForward = $meanForward + $forwardCorrection;
        $correctedMid = $meanMid + $midCorrection;
        $correctedAft = $meanAft + $aftCorrection;
        $quarterMeanDraft = ($correctedForward + $correctedAft + (6 * $correctedMid)) / 8;
        $realTrim = $correctedAft - $correctedForward;
        $hogSagValue = $this->round3((((($correctedForward + $correctedAft) / 2) - $correctedMid) * 100));
        $hogSag = $hogSagValue === 0.0
            ? 'Even'
            : ($hogSagValue > 0 ? $this->formatCm($hogSagValue).' cm Hog' : $this->formatCm(abs($hogSagValue)).' cm Sag');

        $points = $vessel->hydrostaticPoints()->orderBy('draft_m')->get();
        if ($points->count() < 2) {
            throw new RuntimeException('The vessel has no usable hydrostatic table.');
        }

        $previous = null;
        foreach ($points as $point) {
            foreach (['draft_m', 'displacement_mt', 'lcf_m', 'tpc_mt_per_cm', 'mtc_mt_m'] as $field) {
                if ($point->$field === null || !is_numeric($point->$field) || !is_finite((float) $point->$field)) throw new RuntimeException('Invalid hydrostatic field: '.$field);
            }
            if ((float) $point->draft_m <= 0 || (float) $point->displacement_mt < 0 || (float) $point->tpc_mt_per_cm <= 0 || (float) $point->mtc_mt_m <= 0 ||
                ($previous && ((float) $point->draft_m <= (float) $previous->draft_m || (float) $point->displacement_mt < (float) $previous->displacement_mt))) {
                throw new RuntimeException('Hydrostatic table contains duplicate drafts or invalid/non-monotonic values.');
            }
            $previous = $point;
        }
        $displacement = $this->interpolate($points, $quarterMeanDraft, 'displacement_mt');
        $lcf = $this->interpolate($points, $quarterMeanDraft, 'lcf_m');
        $tpc = $this->interpolate($points, $quarterMeanDraft, 'tpc_mt_per_cm');
        $mctcPlus50 = $this->interpolate($points, $quarterMeanDraft + 0.5, 'mtc_mt_m');
        $mctcMinus50 = $this->interpolate($points, $quarterMeanDraft - 0.5, 'mtc_mt_m');
        $diffMctc = $mctcPlus50 - $mctcMinus50;

        $firstTrimCorrection = $realTrim * 100 * $lcf * $tpc / (float) $vessel->lbp_m;
        $secondTrimCorrection = $realTrim * $realTrim * 50 * $diffMctc / (float) $vessel->lbp_m;
        $trimCorrectedDisplacement = $displacement + $firstTrimCorrection + $secondTrimCorrection;
        $densityCorrection = $density === null
            ? 0.0
            : $this->round3($trimCorrectedDisplacement * (($density - 1.025) / 1.025));
        $finalDisplacement = $trimCorrectedDisplacement + $densityCorrection;
        $totalDeductables = array_sum(array_map(fn ($value): float => (float) $value, $deductables));
        $netDisplacement = $finalDisplacement - $totalDeductables;
        $cargoMt = $netDisplacement - (float) $vessel->lightship_mt;

        return [
            'calculation_version' => self::VERSION,
            'mean_forward_m' => $this->round3($meanForward),
            'mean_mid_m' => $this->round3($meanMid),
            'mean_aft_m' => $this->round3($meanAft),
            'apparent_trim_m' => $this->round3($apparentTrim),
            'forward_correction_m' => $this->round3($forwardCorrection),
            'mid_correction_m' => $this->round3($midCorrection),
            'aft_correction_m' => $this->round3($aftCorrection),
            'corrected_forward_m' => $this->round3($correctedForward),
            'corrected_mid_m' => $this->round3($correctedMid),
            'corrected_aft_m' => $this->round3($correctedAft),
            'quarter_mean_draft_m' => $this->round3($quarterMeanDraft),
            'real_trim_m' => $this->round3($realTrim),
            'hog_sag' => $hogSag,
            'sw_displacement_mt' => $this->round3($displacement),
            'lcf_m' => $this->round3($lcf),
            'tpc_mt_per_cm' => $this->round3($tpc),
            'mctc_plus_50_mt_m' => $this->round3($mctcPlus50),
            'mctc_minus_50_mt_m' => $this->round3($mctcMinus50),
            'first_trim_correction_mt' => $this->round3($firstTrimCorrection),
            'second_trim_correction_mt' => $this->round3($secondTrimCorrection),
            'density_correction_mt' => $this->round3($densityCorrection),
            'final_displacement_mt' => $this->round3($finalDisplacement),
            'total_deductables_mt' => $this->round3($totalDeductables),
            'net_displacement_mt' => $this->round3($netDisplacement),
            'cargo_mt' => $this->round3($cargoMt),
        ];
    }

    private function interpolate($points, float $draft, string $field): float
    {
        $first = $points->first();
        $last = $points->last();
        if ($draft < (float) $first->draft_m || $draft > (float) $last->draft_m) {
            throw new RuntimeException(sprintf('Hydrostatic table does not cover %.3f m.', $draft));
        }

        $lower = null;
        $upper = null;
        foreach ($points as $point) {
            $pointDraft = (float) $point->draft_m;
            if (abs($pointDraft - $draft) < 0.0000001) {
                return (float) $point->{$field};
            }
            if ($pointDraft < $draft) {
                $lower = $point;

                continue;
            }
            $upper = $point;
            break;
        }

        if ($lower === null || $upper === null) {
            throw new RuntimeException(sprintf('Cannot interpolate hydrostatics at %.3f m.', $draft));
        }
        $fraction = ($draft - (float) $lower->draft_m) / ((float) $upper->draft_m - (float) $lower->draft_m);

        return (float) $lower->{$field} + (((float) $upper->{$field} - (float) $lower->{$field}) * $fraction);
    }

    private function requirePositive(mixed $value, string $field): void
    {
        if ($value === null || !is_numeric($value) || !is_finite((float) $value) || (float) $value <= 0) {
            throw new RuntimeException("{$field} must be greater than zero.");
        }
    }

    private function requireRange(float $value, float $min, float $max, string $field): void
    {
        if (! is_finite($value) || $value < $min || $value > $max) {
            throw new RuntimeException("{$field} must be between {$min} and {$max} m.");
        }
    }

    private function round3(float $value): float
    {
        $rounded = round($value, 3, PHP_ROUND_HALF_UP);

        return $rounded == 0.0 ? 0.0 : $rounded;
    }

    private function formatCm(float $value): string
    {
        return number_format(round($value, 1, PHP_ROUND_HALF_UP), 1, '.', '');
    }
}
