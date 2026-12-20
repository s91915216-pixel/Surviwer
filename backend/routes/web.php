<?php

use Illuminate\Support\Facades\Route;
Route::view('/privacy', 'privacy');

Route::get('/', fn () => redirect('/admin/login.html'));
Route::get('/admin', fn () => redirect('/admin/login.html'));
