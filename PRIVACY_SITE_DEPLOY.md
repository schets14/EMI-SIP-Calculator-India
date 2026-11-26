# Deploy the website with AWS Amplify

The static website is in `privacy-policy-site/`. The repository-root `amplify.yml` tells Amplify to publish that directory without a frontend framework build. It includes both the privacy policy and the AdMob `app-ads.txt` file.

## Before deploying

1. Confirm the support email in `privacy-policy-site/index.html` is correct and monitored.
2. Review the policy against the app's final behavior, your AdMob/Google consent configuration, and the disclosures you will enter in Play Console (especially Data Safety). This is a project-specific starting draft, not legal advice.
3. Commit and push the website and root `amplify.yml` to your Git provider.

## Amplify Hosting

1. In AWS Console, open **AWS Amplify → Hosting → Create new app → Host web app**.
2. Connect the Git repository and select the branch to publish.
3. Keep the repository root as the app root and use the committed `amplify.yml` build specification.
4. Save and deploy. Amplify will publish `privacy-policy-site/` and provide an HTTPS URL.
5. Open the public HTTPS URL and verify the policy and contact link.
6. Verify `https://<your-domain>/app-ads.txt` returns this exact line:

   ```text
   google.com, pub-8841998984547985, DIRECT, f08c47fec0942fa0
   ```

7. In Google Play Console, set the website under the app's **Store listing → Contact details → Website** to the public website URL on the same domain that serves `app-ads.txt`. Set the privacy-policy field to the policy page URL.

A custom domain is optional, but use the final domain consistently in Google Play Console and in the URL where `app-ads.txt` is served.

The site is static and does not need environment variables, a backend, or a JavaScript framework.
