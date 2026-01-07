# Build instructions for Vercel

1. Push this project to GitHub.
2. Connect Vercel to the GitHub repo.
3. Set build command: `flutter build web --release`
4. Set output directory: `build/web`
5. Deploy.

For manual deploy:
- Run `flutter build web --release`
- Zip the `build/web` folder
- Upload to Vercel dashboard as static site.
