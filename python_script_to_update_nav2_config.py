from ruamel.yaml import YAML
import xml.etree.ElementTree as ET
from ruamel.yaml.scalarstring import DoubleQuotedScalarString

# --- Parse XML ---
def parse_xml_mapping(xml_path):
    """
    Parses the XML file to extract mappings of automatic keys to manual keys.
    Returns a list of tuples (auto_key, manual_key).
    Assumes keys in XML are full dot notation matching YAML structure.
    """
    tree = ET.parse(xml_path)
    root = tree.getroot()
    mappings = []
    last_auto_key = None

    for feature in root.findall('feature'):
        name = feature.attrib.get('name')
        is_auto = feature.attrib.get('automatic') == 'selected'
        is_manual = feature.attrib.get('manual') == 'selected'

        if is_auto:
            last_auto_key = name
        elif is_manual and last_auto_key:
            mappings.append((last_auto_key, name))

    return mappings

# --- Helpers for nested dict key get/set ---

def set_nested_key(d, key_path, value):
    keys = key_path.split('.')
    current = d
    for k in keys[:-1]:
        if k not in current or not isinstance(current[k], dict):
            current[k] = {}
        current = current[k]
    current[keys[-1]] = value

def get_nested_key(d, key_path):
    keys = key_path.split('.')
    current = d
    for k in keys:
        if not isinstance(current, dict) or k not in current:
            return None
        current = current[k]
    return current

# --- Recursive update of ros__parameters dicts in YAML ---
def update_params_recursively(data, mappings, updated_keys, section_path=''):
    if not isinstance(data, dict):
        return

    if 'ros__parameters' in data and isinstance(data['ros__parameters'], dict):
        params = data['ros__parameters']
        for key, new_value in mappings:
            original_value = get_nested_key(params, key)
            if original_value is not None:
                try:
                    # Convert new_value to original value's type
                    if isinstance(original_value, bool):
                        new_val_converted = new_value.lower() == "true"
                    elif isinstance(original_value, int):
                        new_val_converted = int(float(new_value))
                    elif isinstance(original_value, float):
                        new_val_converted = float(new_value)
                    else:
                        new_val_converted = new_value

                    # Preserve quotes if original was quoted string
                    if (
                        isinstance(original_value, str)
                        and hasattr(original_value, 'style')
                        and original_value.style in ['"', "'"]
                    ):
                        new_val_converted = DoubleQuotedScalarString(str(new_val_converted))

                    set_nested_key(params, key, new_val_converted)
                    updated_keys.add(key)
                    section_display = section_path if section_path else "root"
                    print(f"✅ Updated '{key}' in section '{section_display}' to {new_val_converted!r}")
                except Exception as e:
                    print(f"⚠️ Failed to convert value '{new_value}' for key '{key}': {e}")

    # Recurse into nested dicts
    for k, v in data.items():
        if isinstance(v, dict):
            new_section_path = f"{section_path}.{k}" if section_path else k
            update_params_recursively(v, mappings, updated_keys, new_section_path)

# --- Utility: flatten all keys in YAML to dot notation ---
def flatten_yaml_keys(d, parent_key=''):
    """
    Flatten nested dict keys into dot notation strings for all ros__parameters sections.
    Returns a list of all full key paths found under ros__parameters.
    """
    keys = []
    if not isinstance(d, dict):
        return keys

    if 'ros__parameters' in d and isinstance(d['ros__parameters'], dict):
        def _recurse_params(params, prefix):
            for k, v in params.items():
                full_key = f"{prefix}.{k}" if prefix else k
                if isinstance(v, dict):
                    _recurse_params(v, full_key)
                else:
                    keys.append(full_key)
        _recurse_params(d['ros__parameters'], '')

    for k, v in d.items():
        if isinstance(v, dict):
            sub_keys = flatten_yaml_keys(v, f"{parent_key}.{k}" if parent_key else k)
            keys.extend(sub_keys)
    return keys

# --- Update YAML with XML mappings ---
def update_yaml(yaml_path, output_path, mappings):
    yaml = YAML()
    yaml.preserve_quotes = True

    with open(yaml_path, 'r') as f:
        yaml_data = yaml.load(f)

    # Uncomment below to print all keys in YAML to help you fix missing keys
    # print("All YAML ros__parameters keys:")
    # all_keys = flatten_yaml_keys(yaml_data)
    # for k in sorted(all_keys):
    #     print(k)

    updated_keys = set()
    update_params_recursively(yaml_data, mappings, updated_keys)

    not_found = set(k for k, _ in mappings) - updated_keys
    for k in not_found:
        print(f"❌ Key '{k}' not found in YAML. Skipping.")

    with open(output_path, 'w') as f:
        yaml.dump(yaml_data, f)

    print(f"\n✅ YAML updated and saved to '{output_path}'")

# --- Run ---
if __name__ == "__main__":
    xml_path = '/home/sampathkumaritagi/eclipse4.28.0committers-featureide3.11.1-linux64(1)/workspace/amr_navigation/configs/default.xml'
    yaml_path = 'nav2_params.yaml'
    output_path = 'new_variant_nav2_params.yaml'

    mappings = parse_xml_mapping(xml_path)

    # If your XML keys are short (not full dot notation), you must fix them here manually.
    # For example, add prefixes to keys:
    # mappings = [(f"local_costmap.local_costmap.inflation_layer.{k}" if k == 'inflation_radius' else k, v) for k, v in mappings]

    update_yaml(yaml_path, output_path, mappings)