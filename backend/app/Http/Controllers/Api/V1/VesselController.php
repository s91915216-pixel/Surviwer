<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\HydrostaticPoint;
use App\Models\Vessel;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class VesselController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $vessels = Vessel::query()
            ->withCount('hydrostaticPoints')
            ->when($request->string('search')->isNotEmpty(), function ($query) use ($request): void {
                $search = $request->string('search')->toString();
                $query->where(function ($inner) use ($search): void {
                    $inner->where('name', 'like', "%{$search}%")
                        ->orWhere('imo_number', 'like', "%{$search}%")
                        ->orWhere('flag', 'like', "%{$search}%");
                });
            })
            ->orderBy('name')
            ->paginate(min($request->integer('per_page', 50), 100));

        return response()->json($vessels);
    }

    public function show(Vessel $vessel): JsonResponse
    {
        return response()->json([
            'vessel' => $vessel,
            'hydrostatic_points' => $vessel->hydrostaticPoints()->orderBy('draft_m')->get(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $this->validateVessel($request);
        $data['id'] = $data['id'] ?? (string) Str::uuid();
        $vessel = Vessel::create($data);

        return response()->json(['vessel' => $vessel->loadCount('hydrostaticPoints')], 201);
    }

    public function update(Request $request, Vessel $vessel): JsonResponse
    {
        $data = $this->validateVessel($request, $vessel);
        $vessel->update($data);

        return response()->json(['vessel' => $vessel->fresh()->loadCount('hydrostaticPoints')]);
    }

    public function destroy(Vessel $vessel): JsonResponse
    {
        if ($vessel->surveys()->withTrashed()->exists()) {
            return response()->json([
                'message' => 'Cannot delete a vessel that has recorded surveys.',
            ], 409);
        }

        if (\App\Models\User::where('default_vessel_id', $vessel->id)->exists()) {
            return response()->json(['message' => 'Reassign accounts using this vessel before deleting it.'], 409);
        }
        DB::transaction(function () use ($vessel): void {
            \App\Services\AdminAudit::deletion('vessel', (string) $vessel->id);
            $vessel->delete();
        });

        return response()->json(['deleted' => true]);
    }

    public function syncHydrostatics(Request $request, Vessel $vessel): JsonResponse
    {
        $data = $request->validate([
            'points' => ['required', 'array', 'min:2', 'max:5000'],
            'points.*.draft_m' => ['required', 'numeric', 'gt:0', 'max:35'],
            'points.*.volume_m3' => ['nullable', 'numeric', 'min:0'],
            'points.*.displacement_mt' => ['required', 'numeric', 'min:0'],
            'points.*.tpc_mt_per_cm' => ['required', 'numeric', 'gt:0'],
            'points.*.lcb_m' => ['nullable', 'numeric'],
            'points.*.lcf_m' => ['required', 'numeric'],
            'points.*.mtc_mt_m' => ['required', 'numeric', 'gt:0'],
            'points.*.tkm_m' => ['nullable', 'numeric', 'min:0'],
            'points.*.vcb_m' => ['nullable', 'numeric', 'min:0'],
            'points.*.lkm_m' => ['nullable', 'numeric', 'min:0'],
            'points.*.disp_mt' => ['nullable', 'numeric', 'min:0'],
            'points.*.ext_m' => ['nullable', 'numeric'],
        ]);

        $drafts = array_map(static fn (array $point): float => (float) $point['draft_m'], $data['points']);
        $sortedDrafts = $drafts;
        sort($sortedDrafts, SORT_NUMERIC);
        if (count(array_unique($sortedDrafts, SORT_NUMERIC)) !== count($sortedDrafts)) {
            throw \Illuminate\Validation\ValidationException::withMessages([
                'points' => ['Hydrostatic draft values must be unique.'],
            ]);
        }
        for ($index = 1; $index < count($sortedDrafts); $index++) {
            if ($sortedDrafts[$index] <= $sortedDrafts[$index - 1]) {
                throw \Illuminate\Validation\ValidationException::withMessages([
                    'points' => ['Hydrostatic draft values must be strictly increasing.'],
                ]);
            }
        }

        $points = collect($data['points'])->sortBy('draft_m')->values();
        foreach ($points as $index => $point) {
            if ($index > 0 && (float) $point['displacement_mt'] < (float) $points[$index - 1]['displacement_mt']) {
                throw \Illuminate\Validation\ValidationException::withMessages(['points' => ['Displacement must not decrease as draft increases.']]);
            }
        }
        DB::transaction(function () use ($vessel, $data): void {
            $vessel->hydrostaticPoints()->delete();
            $timestamp = now();
            $rows = array_map(static function (array $point) use ($vessel, $timestamp): array {
                return [
                    'id' => (string) Str::uuid(),
                    'vessel_id' => $vessel->id,
                    'draft_m' => $point['draft_m'],
                    'volume_m3' => $point['volume_m3'] ?? null,
                    'displacement_mt' => $point['displacement_mt'],
                    'tpc_mt_per_cm' => $point['tpc_mt_per_cm'],
                    'lcb_m' => $point['lcb_m'] ?? null,
                    'lcf_m' => $point['lcf_m'],
                    'mtc_mt_m' => $point['mtc_mt_m'],
                    'tkm_m' => $point['tkm_m'] ?? null,
                    'vcb_m' => $point['vcb_m'] ?? null,
                    'lkm_m' => $point['lkm_m'] ?? null,
                    'disp_mt' => $point['disp_mt'] ?? null,
                    'ext_m' => $point['ext_m'] ?? null,
                    'source_version' => 'admin-table-v1',
                    'created_at' => $timestamp,
                    'updated_at' => $timestamp,
                ];
            }, $data['points']);
            foreach (array_chunk($rows, 50) as $chunk) {
                HydrostaticPoint::query()->insert($chunk);
            }
        });

        return response()->json([
            'vessel' => $vessel->fresh()->loadCount('hydrostaticPoints'),
            'hydrostatic_points' => $vessel->hydrostaticPoints()->orderBy('draft_m')->get(),
        ]);
    }

    private function validateVessel(Request $request, ?Vessel $existing = null): array
    {
        return $request->validate([
            'id' => ['nullable', 'string', 'max:64'],
            'name' => [$existing ? 'sometimes' : 'required', 'string', 'max:190'],
            'imo_number' => [
                'nullable',
                'string',
                'max:32',
                Rule::unique('vessels', 'imo_number')->ignore($existing?->id, 'id'),
            ],
            'flag' => ['nullable', 'string', 'max:80'],
            'owner' => ['nullable', 'string', 'max:190'],
            'length_m' => ['nullable', 'numeric', 'min:0'],
            'breadth_m' => ['nullable', 'numeric', 'min:0'],
            'max_draft_m' => ['nullable', 'numeric', 'min:0'],
            'lbp_m' => [$existing ? 'sometimes' : 'required', 'numeric', 'gt:0'],
            'lbm_m' => [$existing ? 'sometimes' : 'required', 'numeric', 'gt:0'],
            'lightship_mt' => ['nullable', 'numeric', 'min:0'],
            'lightship_kg' => ['nullable', 'numeric', 'min:0'],
            'constant_mt' => ['nullable', 'numeric', 'min:0'],
            'forward_mark_distance_m' => ['nullable', 'numeric'],
            'mid_mark_distance_m' => ['nullable', 'numeric'],
            'aft_mark_distance_m' => ['nullable', 'numeric'],
        ]);
    }
}
