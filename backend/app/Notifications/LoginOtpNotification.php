<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class LoginOtpNotification extends Notification
{
    use Queueable;

    public function __construct(private readonly string $code) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Your Vessel Draft Survey login code')
            ->greeting('Login verification')
            ->line("Your one-time login code is {$this->code}.")
            ->line('This code expires in 10 minutes and can be used only once.')
            ->line('If you did not request this code, contact your administrator.');
    }
}
