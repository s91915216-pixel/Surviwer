<?php

// Runs the real calculation service without Laravel, using a fixture relation.
namespace App\Models {
    class Vessel {
        public float $lbp_m = 200;
        public float $lbm_m = 180;
        public float $lightship_mt = 10000;
        public float $forward_mark_distance_m = 18;
        public float $mid_mark_distance_m = 9;
        public float $aft_mark_distance_m = -3.6;
        public array $points = [];
        public function hydrostaticPoints(): object { return new class($this->points) implements \IteratorAggregate {
            public function __construct(private array $points) {}
            public function orderBy(string $field): self { usort($this->points, fn ($a, $b) => $a->$field <=> $b->$field); return $this; }
            public function get(): self { return $this; }
            public function count(): int { return count($this->points); }
            public function first(): object { return $this->points[0]; }
            public function last(): object { return $this->points[array_key_last($this->points)]; }
            public function getIterator(): \Traversable { return new \ArrayIterator($this->points); }
        }; }
    }
}
namespace {
    require __DIR__.'/../backend/app/Services/DraftSurveyCalculator.php';
    function check(bool $condition, string $message): void { if (! $condition) throw new \RuntimeException($message); }
    function rejects(callable $action, string $message): void {
        try { $action(); } catch (\RuntimeException) { return; }
        throw new \RuntimeException('Did not reject '.$message);
    }
    $vessel = new \App\Models\Vessel;
    for ($i=0; $i<=40; $i++) {
        $draft=8+$i*0.05;
        $vessel->points[] = (object) ['draft_m'=>$draft,'displacement_mt'=>70000+($draft-9)*1000,'lcf_m'=>10+$draft,'tpc_mt_per_cm'=>20+$draft*0.5,'mtc_mt_m'=>100+$draft*2];
    }
    $readings=['FP'=>9.40,'FS'=>9.42,'MP'=>9.48,'MS'=>9.50,'AP'=>9.55,'AS'=>9.58];
    $calculator = new \App\Services\DraftSurveyCalculator;
    $run=fn () => $calculator->calculate($vessel,$readings,1.025,[100,50,25]);
    $result=$run();
    check($result['quarter_mean_draft_m']===9.497,'quarter mean');
    check($result['net_displacement_mt']===70354.654,'mobile/API displacement parity');
    $vessel->points=array_reverse($vessel->points);
    check($run()['cargo_mt']===$result['cargo_mt'],'unsorted table');
    $vessel->points[]=$vessel->points[0]; rejects($run,'duplicate drafts'); array_pop($vessel->points);
    $vessel->lbp_m=NAN; rejects($run,'nonfinite LBP'); $vessel->lbp_m=200;
    $vessel->points[0]->tpc_mt_per_cm=0; rejects($run,'zero TPC');
    $vessel->points=[]; rejects($run,'missing table');
    echo "Backend calculator regression checks passed; mobile/API fixture results match.\n";
}
