# This script reads text files from blog_live folder. These files are displayed on the blog site
# if the date to publish defined in the files is not in the future.
#
# Format of each blog post text file:
# Line 1: Header (Title of the blog post)
# Line 2: Date to publish (optional, if empty use current date) 
# Line 3 and onwards: Blog content (empty lines are treated as paragraph breaks)
#

$html = @'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Blog</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
'@

# Loop through each text file in the blog_live folder to update LastWriteTime to
# date-to-publish set in second line in the file.
# This will ensure that sorting by LastWriteTime works correctly
# even if the file was created earlier than the intended publish date
Get-ChildItem -Path "D:\blog_live\" -File | 
    ForEach-Object {
        $Reader = [System.IO.StreamReader]::new($_.FullName)
        # skip first line (header)
        $null = $Reader.ReadLine()
        # read second line (date)
        $DateToPublish = $Reader.ReadLine()
        if ([string]::IsNullOrWhiteSpace($DateToPublish)) {
            $DateToPublish = Get-Date 
        }
        else {
            $DateToPublish = [datetime]::Parse($DateToPublish)
        }
        # set LastWriteTime to DateToPublish
        $_.LastWriteTime = $DateToPublish
        $Reader.Close()
        $Reader.Dispose()
    }

# Now read the files again, sorted by LastWriteTime descending
Get-ChildItem -Path "D:\blog_live\" -File | 
    Sort-Object -Property LastWriteTime -Descending | 
    ForEach-Object {     
        # 1. Print the filename (for context)
        Write-Host "--- Reading File: $($_.Name) ---"
        
        # 1. Create a StreamReader object
        $Reader = [System.IO.StreamReader]::new($_.FullName)

        # 2. Read the first line and store it
        $Header = $Reader.ReadLine()    
        Write-Host "Header (First Line): $Header"

        # Read the second line (date)
        $DateToPublish = $Reader.ReadLine()
        # if the date line is empty, use current date
        if ([string]::IsNullOrWhiteSpace($DateToPublish)) {
            $DateToPublish = Get-Date 
        }
        else {
            $DateToPublish = [datetime]::Parse($DateToPublish)
        }

        # if DateToPublish is in the future, skip the rest of the file and continue to next file
        if (($DateToPublish) -gt (Get-Date)) {
            Write-Host "Skipping post dated in the future: $DateToPublish"
            $Reader.Close(); 
            $Reader.Dispose();
        }
        else 
        {
            # append header to html
            $html += [Environment]::NewLine + "<h2>$Header</h2>" + [Environment]::NewLine

            # append date of blog post to html
            $formattedDate = $DateToPublish.ToString("yyyy-MM-dd")
            $html += [Environment]::NewLine + "<h3>Published on: $formattedDate</h3>" + [Environment]::NewLine

            $paragraph = [Environment]::NewLine + "<p>"

            # 3. Use a 'while' loop to read and process all subsequent lines
            while (-not $Reader.EndOfStream) {
                $CurrentLine = $Reader.ReadLine()

                # if line is empty or contains only whitespace then insert an HTML line break
                if ([string]::IsNullOrWhiteSpace($CurrentLine)) {
                    $paragraph += "</p>"
                    # add line break between paragraphs in the text file
                    $paragraph += [Environment]::NewLine
                    $paragraph += "<p>"
                }
                else {
                    $paragraph += $CurrentLine
                    Write-Host "Data Line: $CurrentLine"
                }
            }

        # close paragraph and append to HTML
        $paragraph += "</p>"
        $html += $paragraph

        # 4. Close and dispose of the reader object for this file
        $Reader.Close(); 
        $Reader.Dispose();
    }
}
$html += [Environment]::NewLine + '<div class="home-button-wrapper">' + [Environment]::NewLine 
$html += [Environment]::NewLine + '  <a href="index.html" class="home-button" aria-label="Home">Home</a>' + [Environment]::NewLine
$html += [Environment]::NewLine + "</div>" + [Environment]::NewLine
$html += [Environment]::NewLine + "  </body>" + [Environment]::NewLine + "</html>"

# Write the final HTML content to a file
# if the folder D:\blog_site does not exist, create it
if (-not (Test-Path -Path "D:\blog_site")) {
    New-Item -ItemType Directory -Path "D:\blog_site"
}
Set-Content -Path "D:\blog_site\blog.html" -Value $html

Write-Host "Blog HTML generation complete. Output saved to D:\blog_site\blog.html"

# copy file to project folder D:\DEV\plasma\blog.html 
Copy-Item -Path "D:\blog_site\blog.html" -Destination "D:\DEV\plasma\blog.html" -Force
Write-Host "Blog HTML copied to project folder D:\DEV\plasma\blog.html"

# save current folder location
$CurrentLocation = Get-Location

Set-Location -Path "D:\DEV\plasma"

# Update new blog.html to GitHub repository
git add blog.html
git commit -m "Powershell scripted update to blog.html"
git push

# Restore previous folder location
Set-Location -Path $CurrentLocation

Write-Host "Blog HTML changes pushed to GitHub repository."
Write-Host "Static website will be updated shortly by GitHub Actions."
