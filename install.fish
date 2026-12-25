#!/usr/bin/env fish
# Bootstrap supports both: curl ... | fish and local execution.
set -l repo "https://github.com/Pixelspy123/Kitty-setup-for-my-rice/archive/refs/heads/main.tar.gz"
set -l tmp (mktemp -d)
or begin
    echo "Could not create temporary directory." >&2
    exit 1
end

function cleanup --on-event fish_exit
    if set -q _behemoth_tmp; and test -d "$_behemoth_tmp"
        command rm -rf "$_behemoth_tmp"
    end
end
set -g _behemoth_tmp "$tmp"

if not command -q curl
    echo "curl is required to download Behemoth Kitty." >&2
    exit 1
end
if not command -q tar
    echo "tar is required to extract Behemoth Kitty." >&2
    exit 1
end

echo "Downloading Behemoth Kitty..."
if not curl -fsSL "$repo" -o "$tmp/repository.tar.gz"
    echo "Download failed. Check the repository URL and your connection." >&2
    exit 1
end
if not tar -xzf "$tmp/repository.tar.gz" --strip-components=1 -C "$tmp"
    echo "Could not extract the repository archive." >&2
    exit 1
end
if not test -f "$tmp/installer/behemoth-kitty.sh"
    echo "The downloaded archive does not contain the installer." >&2
    exit 1
end

sh "$tmp/installer/behemoth-kitty.sh" install
set -l result $status
command rm -rf "$tmp"
set -e _behemoth_tmp
exit $result
