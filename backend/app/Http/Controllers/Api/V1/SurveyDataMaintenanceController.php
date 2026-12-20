<?php
namespace App\Http\Controllers\Api\V1;
use App\Http\Controllers\Controller;
use App\Services\SurveyDatasetMaintenance;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
final class SurveyDataMaintenanceController extends Controller {
    public function backup(Request $request, SurveyDatasetMaintenance $maintenance) {
        $data = $maintenance->export((int) $request->user()->id);
        return response()->json($data)->header('Cache-Control', 'no-store')->header('Content-Disposition', 'attachment; filename="survey-data-'.$data['backup_id'].'.json"');
    }
    public function cleanup(Request $request, string $backup, SurveyDatasetMaintenance $maintenance) {
        $request->validate(['password' => ['required', 'string']]);
        if (!Hash::check($request->string('password')->toString(), $request->user()->password)) throw ValidationException::withMessages(['password' => ['The password is incorrect.']]);
        return response()->json($maintenance->cleanupEvidence($backup));
    }
}
