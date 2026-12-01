<?php

use Illuminate\Support\Facades\Route;

Route::get('/', fn () => redirect('/admin/login.html'));
Route::get('/admin', fn () => redirect('/admin/login.html'));
