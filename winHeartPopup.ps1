Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
# Hide the PowerShell console window and its taskbar thumbnail
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
    [DllImport("kernel32.dll")]
    public static extern IntPtr GetConsoleWindow();
    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
"@
$consolePtr = [Win32]::GetConsoleWindow()
if ($consolePtr -ne [IntPtr]::Zero) {
    [Win32]::ShowWindow($consolePtr, 0) # 0 = SW_HIDE
}

$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Width="200" Height="200" WindowStartupLocation="CenterScreen"
    WindowStyle="None" AllowsTransparency="True" Background="Transparent" ShowInTaskbar="False" Topmost="True">
    <Window.Resources>
        <Style TargetType="Window">
            <Setter Property="AllowsTransparency" Value="True"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="WindowStyle" Value="None"/>
            <Setter Property="ShowInTaskbar" Value="False"/>
            <Setter Property="Topmost" Value="True"/>
            <Setter Property="Effect">
                <Setter.Value>
                    <DropShadowEffect Color="#FF1DB954" BlurRadius="30" ShadowDepth="0" Opacity="0.8"/>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Grid>
        <Viewbox>
            <Canvas Width="100" Height="100">
                <!-- Heart shape -->
                <Path x:Name="Heart" Fill="Red" Stroke="White" StrokeThickness="2" Data="M 10,30 
                    A 20,20 0 0,1 50,30
                    A 20,20 0 0,1 90,30
                    Q 90,60 50,90
                    Q 10,60 10,30 Z">
                    <Path.RenderTransform>
                        <ScaleTransform x:Name="HeartScale" ScaleX="0.1" ScaleY="0.1" CenterX="50" CenterY="60"/>
                    </Path.RenderTransform>
                    <Path.Effect>
                        <DropShadowEffect Color="Pink" BlurRadius="20" ShadowDepth="0" Opacity="0.7"/>
                    </Path.Effect>
                </Path>
                <!-- Water fill inside the heart -->
                <Path x:Name="Water" Fill="#3399FF" Opacity="0.7" StrokeThickness="0"
                      Data="M 15,55 
                            Q 50,80 85,55
                            Q 90,60 50,90
                            Q 10,60 15,55 Z">
                    <Path.RenderTransform>
                        <ScaleTransform x:Name="WaterScale" ScaleX="0.1" ScaleY="0.1" CenterX="50" CenterY="60"/>
                    </Path.RenderTransform>
                </Path>
            </Canvas>
        </Viewbox>
    </Grid>
    <Window.Triggers>
        <EventTrigger RoutedEvent="Window.Loaded">
            <BeginStoryboard Name="HeartStoryboard">
                <Storyboard x:Name="HeartSB">
                    <!-- Heart beat (popup and pulse) animation -->
                    <DoubleAnimation Storyboard.TargetName="Heart" Storyboard.TargetProperty="RenderTransform.ScaleX"
                        From="0.1" To="1.2" Duration="0:0:0.13" AutoReverse="True" RepeatBehavior="2x"/>
                    <DoubleAnimation Storyboard.TargetName="Heart" Storyboard.TargetProperty="RenderTransform.ScaleY"
                        From="0.1" To="1.2" Duration="0:0:0.13" AutoReverse="True" RepeatBehavior="2x"/>
                    <!-- Second, smaller beat for a more realistic effect -->
                    <DoubleAnimation Storyboard.TargetName="Heart" Storyboard.TargetProperty="RenderTransform.ScaleX"
                        BeginTime="0:0:0.35" From="1" To="1.1" Duration="0:0:0.09" AutoReverse="True"/>
                    <DoubleAnimation Storyboard.TargetName="Heart" Storyboard.TargetProperty="RenderTransform.ScaleY"
                        BeginTime="0:0:0.35" From="1" To="1.1" Duration="0:0:0.09" AutoReverse="True"/>
                    <!-- Water fill animation (scales up with heart) -->
                    <DoubleAnimation Storyboard.TargetName="Water" Storyboard.TargetProperty="RenderTransform.ScaleX"
                        From="0.1" To="1.2" Duration="0:0:0.13" AutoReverse="True" RepeatBehavior="2x"/>
                    <DoubleAnimation Storyboard.TargetName="Water" Storyboard.TargetProperty="RenderTransform.ScaleY"
                        From="0.1" To="1.2" Duration="0:0:0.13" AutoReverse="True" RepeatBehavior="2x"/>
                    <DoubleAnimation Storyboard.TargetName="Water" Storyboard.TargetProperty="RenderTransform.ScaleX"
                        BeginTime="0:0:0.35" From="1" To="1.1" Duration="0:0:0.09" AutoReverse="True"/>
                    <DoubleAnimation Storyboard.TargetName="Water" Storyboard.TargetProperty="RenderTransform.ScaleY"
                        BeginTime="0:0:0.35" From="1" To="1.1" Duration="0:0:0.09" AutoReverse="True"/>
                    <!-- Fade out animation -->
                    <DoubleAnimation Storyboard.TargetProperty="Opacity"
                        BeginTime="0:0:1.2" From="1" To="0" Duration="0:0:0.5" FillBehavior="HoldEnd"/>
                </Storyboard>
            </BeginStoryboard>
        </EventTrigger>
    </Window.Triggers>
</Window>
"@

if ($host.Runspace.ApartmentState -ne 'STA') {
    powershell -STA -File $MyInvocation.MyCommand.Path
    exit
}

$window = [Windows.Markup.XamlReader]::Parse($xaml) -as [Windows.Window]

# Register a handler to close the window after the animation
$window.AddHandler([Windows.Window]::ContentRenderedEvent, {
    # Wait for the total animation time (1.7s), then close
    Start-Sleep -Milliseconds 1700
    $window.Close()
})

$null = $window.ShowDialog()
