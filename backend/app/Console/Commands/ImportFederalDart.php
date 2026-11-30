<?php

namespace App\Console\Commands;

use App\Models\HydrostaticPoint;
use App\Models\Vessel;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Symfony\Component\Process\Process;

class ImportFederalDart extends Command
{
    protected $signature = 'draft:import-federal
        {database : Path to the encrypted FEDERAL_DART database}
        {--password= : SQLCipher key; omit to enter it securely}
        {--binary= : SQLCipher executable path}
        {--dry-run : Read and validate without writing rows}';

    protected $description = 'Import Federal Dart ship particulars and hydrostatics through SQLCipher';

    public function handle(): int
    {
        $path = (string) $this->argument('database');
        if (! is_file($path) || ! is_readable($path)) {
            $this->error("Database file is not readable: {$path}");

            return self::FAILURE;
        }

        $password = (string) ($this->option('password') ?: env('FEDERAL_DART_DB_PASSWORD', ''));
        if ($password === '') {
            $password = (string) $this->secret('SQLCipher password');
        }
        if ($password === '') {
            $this->error('A SQLCipher password is required.');

            return self::FAILURE;
        }

        $binary = (string) ($this->option('binary') ?: env('SQLCIPHER_BIN', 'sqlcipher'));
        try {
            $particulars = $this->queryCsv(
                $binary,
                $path,
                $password,
                'SELECT * FROM "SHIP_PARTICULARS" LIMIT 1;',
            );
            $hydrostatics = $this->queryCsv(
                $binary,
                $path,
                $password,
                'SELECT * FROM "DISPLACEMENT_0_TRIM" ORDER BY "DRAFTS";',
            );
        } catch (\Throwable $exception) {
            $this->error($exception->getMessage());

            return self::FAILURE;
        }

        if (count($particulars) !== 1 || count($hydrostatics) < 2) {
            $this->error('Expected one ship particulars row and at least two hydrostatic rows.');

            return self::FAILURE;
        }

        $sourceVersion = substr(hash_file('sha256', $path), 0, 16);
        $vesselData = $this->vesselData($particulars[0], $sourceVersion);
        if ($this->option('dry-run')) {
            $this->info('Dry run passed.');
            $this->line('Vessel: '.$vesselData['name']);
            $this->line('Hydrostatic rows: '.count($hydrostatics));

            return self::SUCCESS;
        }

        DB::transaction(function () use ($vesselData, $hydrostatics, $sourceVersion): void {
            $vessel = Vessel::updateOrCreate(
                ['id' => 'federal-dart'],
                $vesselData,
            );

            foreach ($hydrostatics as $row) {
                $draft = $this->number($row['DRAFTS'] ?? null);
                if ($draft === null || $this->number($row['DISPLACEMENT'] ?? null) === null) {
                    throw new \RuntimeException('A hydrostatic row is missing draft or displacement.');
                }

                HydrostaticPoint::updateOrCreate(
                    ['id' => $vessel->id.':'.number_format($draft, 3, '.', '')],
                    [
                        'vessel_id' => $vessel->id,
                        'draft_m' => $draft,
                        'volume_m3' => $this->number($row['VOLUME'] ?? null),
                        'displacement_mt' => $this->number($row['DISPLACEMENT'] ?? null),
                        'tpc_mt_per_cm' => $this->number($row['TPC'] ?? null),
                        'lcb_m' => $this->number($row['LCB'] ?? null),
                        'lcf_m' => $this->number($row['LCF'] ?? null),
                        'mtc_mt_m' => $this->number($row['MTC'] ?? null),
                        'tkm_m' => $this->number($row['TKM'] ?? null),
                        'vcb_m' => $this->number($row['VCB'] ?? null),
                        'lkm_m' => $this->number($row['LKM'] ?? null),
                        'disp_mt' => $this->number($row['DISP'] ?? null),
                        'ext_m' => $this->number($row['EXT'] ?? null),
                        'source_version' => $sourceVersion,
                    ],
                );
            }
        });

        $this->info('Federal Dart master data imported successfully.');
        $this->line('Hydrostatic rows: '.count($hydrostatics));

        return self::SUCCESS;
    }

    /** @return list<array<string, string|null>> */
    private function queryCsv(string $binary, string $path, string $password, string $sql): array
    {
        $keyCommand = "PRAGMA key='".str_replace("'", "''", $password)."';";
        $process = new Process([$binary, '-readonly', '-header', '-csv', '-cmd', $keyCommand, $path, $sql]);
        $process->setTimeout(120);
        $process->run();
        if (! $process->isSuccessful()) {
            throw new \RuntimeException(trim($process->getErrorOutput()) ?: 'SQLCipher query failed.');
        }

        $lines = preg_split('/\R/', trim($process->getOutput())) ?: [];
        $lines = array_values(array_filter($lines, static fn (string $line): bool => $line !== '' && $line !== 'ok' && $line !== '--'));
        if ($lines === []) {
            return [];
        }

        $headers = str_getcsv(array_shift($lines));
        $rows = [];
        foreach ($lines as $line) {
            $values = str_getcsv($line);
            if (count($values) !== count($headers)) {
                throw new \RuntimeException('SQLCipher returned malformed CSV data.');
            }
            $rows[] = array_combine($headers, $values);
        }

        return $rows;
    }

    /** @param array<string, string|null> $row */
    private function vesselData(array $row, string $sourceVersion): array
    {
        return [
            'name' => $row['SHIPNAME'] ?? 'Federal Dart',
            'imo_number' => $row['IMO'] ?? null,
            'callsign' => $row['CALLSIGN'] ?? null,
            'length_m' => $this->number($row['LENGTH'] ?? null),
            'breadth_m' => $this->number($row['BREDTH'] ?? null),
            'max_draft_m' => $this->number($row['MAXDRAFT'] ?? null),
            'lbp_m' => $this->number($row['LBP'] ?? null),
            'lbm_m' => $this->number($row['LBM'] ?? null),
            'summer_draft_m' => $this->number($row['SUMMERDRAFT'] ?? null),
            'winter_draft_m' => $this->number($row['WINTERDRAFT'] ?? null),
            'fwa_mm' => $this->number($row['FWA'] ?? null),
            'lightship_mt' => $this->number($row['LTSHIP'] ?? null),
            'constant_mt' => $this->number($row['CONSTANT'] ?? null),
            'forward_mark_distance_m' => $this->number($row['FWDCORRECTION'] ?? null),
            'mid_mark_distance_m' => $this->number($row['MIDCORRECTION'] ?? null),
            'aft_mark_distance_m' => $this->number($row['AFTCORRECTION'] ?? null),
            'owner' => $row['OWNER'] ?? null,
            'flag' => $row['FLAG'] ?? null,
            'official_number' => $row['OFFICIALNO'] ?? null,
            'source_name' => 'FEDERAL_DART.DB',
            'source_version' => $sourceVersion,
        ];
    }

    private function number(?string $value): ?float
    {
        if ($value === null || trim($value) === '' || strtoupper(trim($value)) === 'NIL') {
            return null;
        }

        return is_numeric(trim($value)) ? (float) trim($value) : null;
    }
}
