# Rover Status

A small Windows status window that reads Rover's unread notification count from a dedicated Chrome app profile.

## First run

Run `dotnet run --project RoverStatus.csproj`. Chrome opens Rover in a separate profile under `%LOCALAPPDATA%\TMMacros\RoverStatus\ChromeProfile`. Sign in to Rover in that window once. The status window then reports whether the unread count is above zero. Login remains in Chrome; the app does not store a Rover password or copy browser cookies.

## Later runs

Run the same command. If Chrome is not running, the app opens the Rover Chrome app with the saved profile and checks its notification label. Choose **Check again** to refresh the result.
