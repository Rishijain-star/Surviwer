<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;

class MakeAdmin extends Command
{
    protected $signature = 'draft:make-admin
        {--email= : Admin email}
        {--username= : Admin username}
        {--name= : Display name}';

    protected $description = 'Create or promote a user account to administrator';

    public function handle(): int
    {
        $email = (string) ($this->option('email') ?: $this->ask('Admin email'));
        $username = (string) ($this->option('username') ?: $this->ask('Admin username'));
        $name = (string) ($this->option('name') ?: $this->ask('Admin name'));
        $password = (string) $this->secret('Admin password');
        $confirmation = (string) $this->secret('Confirm password');

        if ($password === '' || $password !== $confirmation) {
            $this->error('Passwords do not match or are empty.');

            return self::FAILURE;
        }

        User::updateOrCreate(
            ['email' => $email],
            [
                'name' => $name,
                'username' => $username,
                'password' => Hash::make($password),
                'role' => 'admin',
                'is_active' => true,
            ],
        );

        $this->info('Administrator account is ready.');

        return self::SUCCESS;
    }
}
