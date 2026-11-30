"""Replace module definitions inside the prebuilt magepack bundles with the current sources.

The bundles (application/app/design/frontend/Magelab/cdr/web/magepack/*.min.js) are committed, prebuilt by CDR, and
magepack bundling is on: a module listed in a bundle is served from the bundle, not from its own file. After changing
one of the modules below, run:  python3 bin/patch-magepack.py application
Add a module here when a change to it must reach the storefront. (Regenerating the bundles with magepack is the
proper fix, it needs a running storefront.)
"""
import json, re, sys
root = sys.argv[1]
mp = root + '/app/design/frontend/Magelab/cdr/web/magepack/'
mods = {
    'bundle-cms.min.js': {
        'Magelab_VehicleCatalog/js/finder': 'modules/module-magelab-vehicle-catalog/src/view/frontend/web/js/finder.js',
        'Magelab_VehicleCatalog/js/preselect': 'modules/module-magelab-vehicle-catalog/src/view/frontend/web/js/preselect.js',
    },
    'bundle-common.min.js': {
        'Magelab_Garage/js/view/header-vehicle': 'modules/module-magelab-garage/src/view/frontend/web/js/view/header-vehicle.js',
        'text!Magelab_Garage/template/cdr-header-vehicle.html': 'app/design/frontend/Magelab/cdr/Magelab_Garage/web/template/cdr-header-vehicle.html',
    },
}
for bundle, items in mods.items():
    s = open(mp + bundle).read()
    for name, src in items.items():
        starts = [m.start() for m in re.finditer(r'define\("', s)]
        start = s.index('define("%s"' % name)
        nxt = [x for x in starts if x > start]
        if nxt:
            end = nxt[0] - 1
            assert s[end] == ',', (name, s[end-10:end+10])
        else:
            end = len(s.rstrip().rstrip(';'))
        code = open(root + '/' + src).read()
        if name.startswith('text!'):
            new = 'define("%s",function(){return %s})' % (name, json.dumps(code))
        else:
            code = code.strip().rstrip(';')
            i = code.index('define(')
            new = code[:i] + 'define("%s",' % name + code[i + len('define('):]
        s = s[:start] + new + s[end:]
        print(bundle, name, 'replaced', end - start, '->', len(new))
    open(mp + bundle, 'w').write(s)
