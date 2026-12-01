"""Recognize recipe outputs for both local regeneration and the managed writer."""


def derived(path, has_sidecar):
    if any(part.endswith('.bundle') for part in path.parts[1:-1]) or path.suffix == '.ttrd':
        return True
    if path.suffix == '.ttrp':
        return has_sidecar(path.with_suffix('.ttrd'))
    if len(path.parts) > 2 and path.name in ('README.md', 'README.cs.md'):
        suffix = '.cs.ttrd' if path.name == 'README.cs.md' else '.ttrd'
        sidecar = path.parent.name + suffix
        return has_sidecar(path.parent / sidecar) or has_sidecar(path.parent.parent / sidecar)
    return False
